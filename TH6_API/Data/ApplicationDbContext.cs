using Microsoft.EntityFrameworkCore;
using TH6_API.Models;

namespace TH6_API.Data
{
    public class ApplicationDbContext : DbContext
    {
        public ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
            : base(options)
        {
        }

        public DbSet<User> Users { get; set; }

        protected override void OnModelCreating(ModelBuilder modelBuilder)
        {
            base.OnModelCreating(modelBuilder);

            // Configure User entity
            modelBuilder.Entity<User>()
                .HasIndex(u => u.Username)
                .IsUnique();

            modelBuilder.Entity<User>()
                .HasIndex(u => u.Email)
                .IsUnique();

            // Seed default users
            modelBuilder.Entity<User>().HasData(
                new User
                {
                    Id = 1,
                    Username = "admin",
                    Email = "admin@example.com",
                    PasswordHash = BCrypt.Net.BCrypt.HashPassword("Admin@123"),
                    FirstName = "Admin",
                    LastName = "User",
                    Role = "Admin",
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow,
                    PhoneNumber = "0123456789",
                    Address = "123 Admin Street"
                },
                new User
                {
                    Id = 2,
                    Username = "manager",
                    Email = "manager@example.com",
                    PasswordHash = BCrypt.Net.BCrypt.HashPassword("Manager@123"),
                    FirstName = "Manager",
                    LastName = "User",
                    Role = "Manager",
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow,
                    PhoneNumber = "0987654321",
                    Address = "456 Manager Avenue"
                },
                new User
                {
                    Id = 3,
                    Username = "user",
                    Email = "user@example.com",
                    PasswordHash = BCrypt.Net.BCrypt.HashPassword("User@123"),
                    FirstName = "Regular",
                    LastName = "User",
                    Role = "User",
                    IsActive = true,
                    CreatedAt = DateTime.UtcNow,
                    PhoneNumber = "0555666777",
                    Address = "789 User Road"
                }
            );
        }
    }
}
