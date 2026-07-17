package com.shop.productapi;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.web.servlet.MockMvc;

import static org.springframework.http.MediaType.APPLICATION_JSON;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
class ProductControllerTest {

    @Autowired
    private MockMvc mvc;

    @Test
    void createAndListProducts() throws Exception {
        mvc.perform(post("/api/products")
                        .contentType(APPLICATION_JSON)
                        .content("{\"name\":\"Test Item\",\"price\":10.50,\"stock\":5}"))
           .andExpect(status().isCreated());

        mvc.perform(get("/api/products"))
           .andExpect(status().isOk())
           .andExpect(jsonPath("$[0].name").value("Test Item"));
    }

    @Test
    void rejectsInvalidProduct() throws Exception {
        mvc.perform(post("/api/products")
                        .contentType(APPLICATION_JSON)
                        .content("{\"name\":\"\",\"price\":-1}"))
           .andExpect(status().isBadRequest());
    }
}
