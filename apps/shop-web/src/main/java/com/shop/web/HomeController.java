package com.shop.web;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.client.RestClient;

import java.util.List;

@Controller
public class HomeController {

    private static final Logger log = LoggerFactory.getLogger(HomeController.class);
    private final RestClient productApiClient;

    public HomeController(RestClient productApiClient) {
        this.productApiClient = productApiClient;
    }

    @GetMapping("/")
    public String home(Model model) {
        List<ProductDto> products = List.of();
        boolean apiUp = true;
        try {
            products = productApiClient.get()
                    .uri("/api/products")
                    .retrieve()
                    .body(new ParameterizedTypeReference<List<ProductDto>>() {});
        } catch (Exception e) {
            log.error("product-api unavailable: {}", e.getMessage());
            apiUp = false;
        }
        model.addAttribute("products", products);
        model.addAttribute("apiUp", apiUp);
        return "index";
    }
}
