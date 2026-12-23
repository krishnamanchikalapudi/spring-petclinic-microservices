/*
 * Copyright 2002-2021 the original author or authors.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
package org.springframework.samples.petclinic.config;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.cloud.config.server.EnableConfigServer;
import org.springframework.context.annotation.Bean;
import org.springframework.web.servlet.HandlerMapping;
import org.springframework.web.servlet.handler.SimpleUrlHandlerMapping;

import java.util.LinkedHashMap;
import java.util.Map;

/**
 * @author Maciej Szarlinski
 */
@EnableConfigServer
@SpringBootApplication
public class ConfigServerApplication {

	public static void main(String[] args) {
		SpringApplication.run(ConfigServerApplication.class, args);
	}

	@Bean
	HandlerMapping swaggerUiHandlerMapping(
			@Qualifier("resourceHandlerMapping") HandlerMapping resourceHandlerMapping) {
		Map<String, Object> urlMap = new LinkedHashMap<>();
		SimpleUrlHandlerMapping mapping = new SimpleUrlHandlerMapping();
		mapping.setOrder(-1);
		if (resourceHandlerMapping instanceof SimpleUrlHandlerMapping simple) {
			mapping.setPatternParser(simple.getPatternParser());
			simple.getUrlMap().forEach((pattern, handler) -> {
				if (pattern.startsWith("/swagger-ui") || pattern.startsWith("/webjars")) {
					urlMap.put(pattern, handler);
				}
			});
		}
		mapping.setUrlMap(urlMap);
		return mapping;
	}
}
