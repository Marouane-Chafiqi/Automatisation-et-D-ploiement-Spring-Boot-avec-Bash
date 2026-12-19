package ma.ens.springbash;

import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
public class TaskController {

    private final TaskRepository repository;

    public TaskController(TaskRepository repository) {
        this.repository = repository;
    }

    @GetMapping("/")
    public Map<String, Object> home() {
        return Map.of(
                "application", "springbash",
                "message", "Application Spring Boot deployee avec des scripts Bash",
                "endpoints", List.of("/api/tasks", "/actuator/health"));
    }

    @GetMapping("/api/tasks")
    public List<Task> all() {
        return repository.findAll();
    }

    @PostMapping("/api/tasks")
    public Task create(@RequestBody Task task) {
        task.setId(null);
        return repository.save(task);
    }
}
