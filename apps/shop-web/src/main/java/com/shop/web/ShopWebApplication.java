package com.shop.web;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import org.springframework.web.client.RestClient;

@SpringBootApplication
public class ShopWebApplication {

    public static void main(String[] args) {
        SpringApplication.run(ShopWebApplication.class, args);
    }

    @Bean
    RestClient productApiClient(org.springframework.beans.factory.annotation.Value("${product.api.url}") String baseUrl) {
        return RestClient.builder().baseUrl(baseUrl).build();
    }
}
