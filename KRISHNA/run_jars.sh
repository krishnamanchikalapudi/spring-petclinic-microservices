
#!/usr/bin/env bash
arg="${1:-START}"

APP_MODULES=(config-server discovery-server customers-service visits-service vets-service genai-service api-gateway admin-server)
APP_PORTS=(8888 8761 8081 8082 8083 8084 8080 9090)

clear
build(){
  echo ""
  echo " --------------------------------- "
  echo "Building the Spring Petclinic microservices project..."
  mvn clean package -DskipTests -q

  mkdir -p ./target && chmod 755 ./target
}


echo ""
echo " --------------------------------- "
echo "Listing all JAR files for the Spring Petclinic modules"
find_jar() {
  ls "$1"/target/*.jar 2>/dev/null | grep -v -- '-sources\|-javadoc\|\.original' | head -n 1 || true
}
count=1
for module in "${APP_MODULES[@]}"; do
  echo "JAR for ${count}. ${module}: $(find_jar "spring-petclinic-${module}")"
  count=$((count + 1))
done

# Starts a Spring Boot jar in the background and records its PID in target/<name>.pid.
start_app() {
  local module="$1" port="$2" name="$3" jar
  jar=$(find_jar "${module}")
  
  # Kill service if already running
  if [ -f "./target/${name}.pid" ]; then
    # kill -9 "$(cat "./target/${name}.pid")" 2>/dev/null || true
    kill -9 $(lsof -t -i:$port)
    rm -f "./target/${name}.pid"
  fi

  # Start the service in the background and record its PID
  nohup java -jar "${jar}" --server.port="${port}" > "./target/${name}.log" 2>&1 &
  echo $! > "./target/${name}.pid"
}
wait_for_service() {
  local name="$1" port="$2" timeout="${3:-120}" waited=0
  # curl --silent --fail --output /dev/null "http://localhost:${port}/actuator/health";
  while ! curl --silent --fail --output /dev/null "http://localhost:${port}/actuator/health"; do
    sleep 5
    waited=$((waited + 5))
    if [ "$waited" -ge "$timeout" ]; then
      echo "Service $name did not become healthy within $timeout seconds."
      return 1
    fi
  done
  echo "Service $name is healthy."
}

start_all(){
  echo ""
  echo " --------------------------------- "
  echo "Starting the Spring Petclinic microservices applications..."


  echo "      1. [CONFIG] Config Server at 8888"
  start_app spring-petclinic-config-server 8888 config-server
  wait_for_service config-server 8888

  echo "      2. [DISCOVERY] Discovery Server at 8761"
  start_app spring-petclinic-discovery-server 8761 discovery-server
  wait_for_service discovery-server 8761

  echo "      3. [SERVICE] Customers Service at 8081"
  start_app spring-petclinic-customers-service 8081 customers-service

  echo "      4. [SERVICE] Visits Service at 8082"
  start_app spring-petclinic-visits-service 8082 visits-service

  echo "      5. [SERVICE] Vets Service at 8083"
  start_app spring-petclinic-vets-service 8083 vets-service

  echo "      6. [SERVICE] GenAI Service at 8084"
  start_app spring-petclinic-genai-service 8084 genai-service

  echo "      7. [UI] API Gateway at 8080"
  start_app spring-petclinic-api-gateway 8080 api-gateway

  echo "      8. [SERVICE] Admin Server at 9090"
  start_app spring-petclinic-admin-server 9090 admin-server

  for service in "customers-service 8081" "visits-service 8082" "vets-service 8083" "genai-service 8084" "api-gateway 8080" "admin-server 9090"; do
    # shellcheck disable=SC2086
    wait_for_service ${service}
  done
  echo "ALL apps started..."
}

stop_all(){
  for i in "${!APP_PORTS[@]}"; do
    port="${APP_PORTS[$i]}"
    module="${APP_MODULES[$i]}"
    # pid_file="./target/${module}.pid"
    # if [ -f "$pid_file" ]; then
    #   pid=$(cat "$pid_file")
      if kill -0 "$pid" >/dev/null 2>&1; then
        echo "Stopping service $module on port $port (PID $pid)..."
        kill -9 "$pid" &
        rm -f "$pid_file" 2>/dev/null
        sleep 1
      fi
    # fi
  done

  rm -rf ./target && mvn clean -q
}
health_check() {
  echo ""
  echo " --------------------------------- "
  echo " HEALTH CHECKS..."
  count=1
  for i in "${!APP_PORTS[@]}"; do
    port="${APP_PORTS[$i]}"
    http_code=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:$port/actuator/health")
    if [ "$http_code" -eq 200 ]; then
      echo "   ${count}. HTTP Status: $http_code, Service on port $port is healthy."
    else
      echo "   ${count}. HTTP Status: $http_code, Service on port $port is not healthy."
    fi
    count=$((count+1))
  done
}
apidocs_check(){
  echo ""
  echo " --------------------------------- "
  echo " API DOCS CHECKS..."
  count=1
  for i in "${!APP_PORTS[@]}"; do
    port="${APP_PORTS[$i]}"
    http_code=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:$port/api-docs")
    if [ "$http_code" -eq 200 ]; then
      echo "   ${count}. HTTP Status: $http_code, Service on port $port API DOCS is available."
    else
      echo "   ${count}. HTTP Status: $http_code, Service on port $port API DOCS is not available."
    fi
    count=$((count+1))
  done
}
swagger_check(){
  echo ""
  echo " --------------------------------- "
  echo " SWAGGER CHECKS..."
  count=1
  for i in "${!APP_PORTS[@]}"; do
    port="${APP_PORTS[$i]}"
    http_code=$(curl -s -o /dev/null -w "%{http_code}" "http://localhost:$port/swagger-ui/index.html")
    if [ "$http_code" -eq 200 ]; then
      echo "   ${count}. HTTP Status: $http_code, Service on port $port SWAGGER is available."
    else
      echo "   ${count}. HTTP Status: $http_code, Service on port $port SWAGGER is NOT available."
    fi
    count=$((count+1))
  done
}
check_all() {
  health_check
  apidocs_check
  swagger_check
}

# Normalize argument to uppercase
arg=$(printf '%s' "$arg" | tr '[:lower:]' '[:upper:]' | xargs)
echo "User Action: ${arg}"

case $arg in
  BUILD)
    build
    ;;
  ALL|START|UP|DEFAULT)
    stop_all &&  echo ""
    build && echo ""
    start_all && echo ""
    healthcheck_all && echo ""
    apidocs_check && echo ""
    swagger_check && echo ""
    ;;
  STOP)
    stop_all
    ;;
  HEALTH|PORTS)
    health_check
    ;;
  APIDOCS|API|DOCS)
    apidocs_check
    ;;
  SWAGGER|YML|YAML)
    swagger_check
    ;;
  STATUS|CHECK)
    check_all
    ;;
  *)
  echo "Usage: $0 <START|STOP|HEALTH|APIDOCS|SWAGGER|BUILD>"
  exit 1
  ;;
esac
