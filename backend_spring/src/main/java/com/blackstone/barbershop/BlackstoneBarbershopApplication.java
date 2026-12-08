package com.blackstone.barbershop;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

@SpringBootApplication
@EnableScheduling
public class BlackstoneBarbershopApplication {
    public static void main(String[] args) {
        SpringApplication.run(BlackstoneBarbershopApplication.class, args);
    }
}
