package edu.example.fx_core.service;

import edu.example.fx_core.model.UserEntity;
import edu.example.fx_core.model.UserRole;
import edu.example.fx_core.model.UserEntity;
import edu.example.fx_core.model.UserRole;
import edu.example.fx_core.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.util.Collections;

@Component
@RequiredArgsConstructor
@Slf4j
public class DataInitializer implements CommandLineRunner {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Override
    public void run(String... args) throws Exception {
        String encodedPassword = passwordEncoder.encode("password");

        // 1. Массовая инициализация — только если таблица пуста
        if (userRepository.count() == 0) {
            log.info("Запуск автоматической инициализации тестовых пользователей через Java BCrypt...");

            userRepository.save(UserEntity.builder()
                    .name("Admin")
                    .phone("+79991112233")
                    .password(encodedPassword)
                    .roles(Collections.singleton(UserRole.ROLE_ADMIN))
                    .build());

            userRepository.save(UserEntity.builder()
                    .name("User")
                    .phone("+79994445566")
                    .password(encodedPassword)
                    .role(UserRole.ROLE_USER)
                    .build());

            userRepository.save(UserEntity.builder()
                    .name("Chef")
                    .phone("+79997778899")
                    .password(encodedPassword)
                    .role(UserRole.ROLE_SUPPORT)
                    .build());

            log.info("Все начальные пользователи успешно созданы.");
        } else {
            log.info("Инициализация начальных пользователей пропущена: в fx_db уже есть данные.");
        }
    }
}
