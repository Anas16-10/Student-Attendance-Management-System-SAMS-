<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Login - Student Attendance System</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <script src="https://unpkg.com/@lottiefiles/lottie-player@latest/dist/lottie-player.js"></script>
    <style>
        body {
            min-height: 100vh;
            background: linear-gradient(135deg, #f8fafc 0%, #e0e7ff 100%);
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .login-wrapper {
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .login-card {
            background: rgba(255,255,255,0.85);
            box-shadow: 0 8px 32px 0 rgba(31, 38, 135, 0.18);
            border-radius: 2rem;
            padding: 2.5rem 2.5rem 2rem 2.5rem;
            max-width: 400px;
            width: 100%;
            display: flex;
            flex-direction: column;
            align-items: center;
            backdrop-filter: blur(8px);
        }
        .login-card .animation {
            width: 90px;
            margin-bottom: 1.2rem;
        }
        .login-card h2 {
            font-size: 2rem;
            font-weight: 700;
            color: var(--primary-color);
            margin-bottom: 0.5rem;
        }
        .login-card p {
            color: var(--gray-500);
            margin-bottom: 1.5rem;
        }
        .login-card .form-group {
            width: 100%;
            margin-bottom: 1.2rem;
        }
        .login-card .form-label {
            font-weight: 600;
            margin-bottom: 0.3rem;
            color: var(--gray-700);
        }
        .login-card .form-control {
            width: 100%;
            padding: 0.85rem 1rem;
            border-radius: 0.75rem;
            border: 1px solid var(--gray-200);
            font-size: 1rem;
            background: #f8fafc;
            margin-top: 0.2rem;
        }
        .login-card .form-control:focus {
            border-color: var(--primary-color);
            outline: none;
            background: #fff;
        }
        .login-card .btn {
            width: 100%;
            padding: 0.9rem 0;
            font-size: 1.1rem;
            border-radius: 0.75rem;
            font-weight: 700;
            margin-top: 0.5rem;
            margin-bottom: 0.5rem;
        }
        .login-card .alert {
            width: 100%;
            margin-top: 1rem;
        }
        @media (max-width: 600px) {
            .login-card {
                padding: 1.5rem 0.5rem 1rem 0.5rem;
                border-radius: 1.2rem;
            }
        }
    </style>
</head>
<body>
    <div class="login-wrapper">
        <div class="login-card card animate-fade-in">
            <!-- Animated Icon using Lottie -->
            <div class="animation">
                <lottie-player src="https://assets2.lottiefiles.com/packages/lf20_zrqthn6o.json" background="transparent" speed="1" loop autoplay></lottie-player>
            </div>

            <h2 class="text-center">Welcome Back!</h2>
            <p class="text-center text-gray-600 mb-4">Please login to continue</p>
            
            <form action="LoginServlet" method="post">
                <div class="form-group">
                    <label class="form-label" for="role">Role</label>
                    <select class="form-control" name="role" id="role" required>
                        <option value="admin">Admin</option>
                        <option value="teacher">Teacher</option>
                        <option value="student">Student</option>
                    </select>
                </div>

                <div class="form-group">
                    <label class="form-label" for="username">Username</label>
                    <input class="form-control" type="text" name="username" id="username" required>
                </div>

                <div class="form-group">
                    <label class="form-label" for="password">Password</label>
                    <input class="form-control" type="password" name="password" id="password" required>
                </div>

                <button type="submit" class="btn btn-primary w-full">Login</button>
            
                <% if(request.getParameter("error") != null) { %>
                    <div class="alert alert-danger mt-4">Invalid credentials, please try again.</div>
                <% } %>
            </form>
        </div>
    </div>
</body>
</html>
