using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using TH6_API.DTOs;
using TH6_API.Services;

namespace TH6_API.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    [Authorize]
    public class UsersController : ControllerBase
    {
        private readonly IUserService _userService;

        public UsersController(IUserService userService)
        {
            _userService = userService;
        }

        [HttpGet("{id}")]
        public async Task<IActionResult> GetUser(int id)
        {
            var user = await _userService.GetUserByIdAsync(id);
            return user != null ? Ok(user) : NotFound();
        }

        [HttpGet]
        [Authorize(Roles = "Admin,Manager")]
        public async Task<IActionResult> GetAllUsers()
        {
            var users = await _userService.GetAllUsersAsync();
            return Ok(users);
        }

        [HttpPut("{id}")]
        public async Task<IActionResult> UpdateUser(int id, [FromBody] UpdateUserRequest request)
        {
            var currentUserId = int.Parse(User.FindFirst(ClaimTypes.NameIdentifier)?.Value ?? "0");
            var userRole = User.FindFirst(ClaimTypes.Role)?.Value;

            Console.WriteLine($"=== UpdateUser ===");
            Console.WriteLine($"ID from URL: {id}");
            Console.WriteLine($"Current User ID: {currentUserId}");
            Console.WriteLine($"User Role: {userRole}");
            Console.WriteLine($"Request: {request.FirstName} {request.LastName}");

            // Users can only update their own profile, admins can update anyone
            if (currentUserId != id && userRole != "Admin")
            {
                Console.WriteLine("❌ Forbidden: User can only update their own profile");
                return Forbid();
            }

            var user = await _userService.UpdateUserAsync(id, request);
            
            if (user != null)
            {
                Console.WriteLine("✅ User updated successfully");
                return Ok(user);
            }
            else
            {
                Console.WriteLine($"❌ User not found: {id}");
                return NotFound();
            }
        }

        [HttpDelete("{id}")]
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> DeleteUser(int id)
        {
            var success = await _userService.DeleteUserAsync(id);
            return success ? Ok(new { message = "User deleted successfully" }) : NotFound();
        }

        [HttpPatch("{id}/toggle-status")]
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> ToggleUserStatus(int id)
        {
            var success = await _userService.ToggleUserStatusAsync(id);
            return success ? Ok(new { message = "User status toggled successfully" }) : NotFound();
        }

        [HttpPatch("{id}/role")]
        [Authorize(Roles = "Admin")]
        public async Task<IActionResult> UpdateUserRole(int id, [FromBody] dynamic request)
        {
            string role = request.role;
            var success = await _userService.UpdateUserRoleAsync(id, role);
            return success ? Ok(new { message = "User role updated successfully" }) : BadRequest();
        }
    }
}
