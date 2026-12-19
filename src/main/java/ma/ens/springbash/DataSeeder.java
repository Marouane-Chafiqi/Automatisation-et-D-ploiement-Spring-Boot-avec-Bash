package ma.ens.springbash;

import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class DataSeeder {

    @Bean
    CommandLineRunner seed(TaskRepository repository) {
        return args -> {
            repository.save(new Task(null, "Ecrire run.sh", true));
            repository.save(new Task(null, "Ecrire stop.sh", true));
            repository.save(new Task(null, "Deployer avec deploy.sh", false));
        };
    }
}
