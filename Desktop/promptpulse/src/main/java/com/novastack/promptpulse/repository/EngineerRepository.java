package com.novastack.promptpulse.repository;
import org.springframework.data.jpa.repository.*;
import com.novastack.promptpulse.model.*;

public interface EngineerRepository extends JpaRepository<Engineer, Long> {
    // Custom query methods can be defined here if needed

}
