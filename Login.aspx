<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="FinalAssignmentWAD.Login" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Sign In - TDMS Seri Harmoni</title>

    <!-- Bootstrap 5, Icons & Google Fonts -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css" rel="stylesheet" />
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600;700&family=Playfair+Display:wght@500;600;700&display=swap" rel="stylesheet" />

    <!-- CSS Asing untuk Login -->
    <link href="Styles/login.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server" DefaultButton="btnSignIn">
        <asp:HiddenField ID="hfRole" runat="server" ClientIDMode="Static" Value="Admin" />

        <div class="login-wrapper">

            <!-- PANEL KIRI -->
            <section class="login-left">
                <svg class="login-bg-art" viewBox="0 0 700 800" fill="none" xmlns="http://www.w3.org/2000/svg" preserveAspectRatio="xMidYMax slice">
                    <path d="M0 560 H700 M0 640 H700 M40 560 V420 H260 V560 M260 460 H480 V560 M480 410 H680 V560" stroke="#ffffff" stroke-width="1.5" />
                    <path d="M80 420 L150 370 L220 420 M510 410 L580 360 L650 410" stroke="#dfc07b" stroke-width="1.5" />
                    <rect x="65" y="455" width="38" height="45" stroke="#ffffff" stroke-width="1.2" />
                    <rect x="130" y="455" width="38" height="45" stroke="#ffffff" stroke-width="1.2" />
                    <rect x="195" y="455" width="38" height="45" stroke="#ffffff" stroke-width="1.2" />
                    <rect x="520" y="448" width="42" height="50" stroke="#ffffff" stroke-width="1.2" />
                    <rect x="595" y="448" width="42" height="50" stroke="#ffffff" stroke-width="1.2" />
                    <path d="M40 700 H235 C245 700 250 692 250 682 V652 L228 622 H60 C48 622 40 630 40 642 Z" stroke="#dfc07b" stroke-width="2" />
                    <circle cx="92" cy="702" r="19" stroke="#dfc07b" stroke-width="2" />
                    <circle cx="200" cy="702" r="19" stroke="#dfc07b" stroke-width="2" />
                    <path d="M350 715 H610 C622 715 628 706 628 694 V646 L602 612 H375 C360 612 350 622 350 636 Z" stroke="#ffffff" stroke-width="1.8" />
                    <circle cx="415" cy="716" r="22" stroke="#ffffff" stroke-width="1.8" />
                    <circle cx="560" cy="716" r="22" stroke="#ffffff" stroke-width="1.8" />
                </svg>

                <div class="left-content">
                    <div class="brand-row">
                        <svg class="brand-logo-lg" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
                            <g stroke="#dfc07b" stroke-width="2.1" fill="none">
                                <ellipse cx="32" cy="18" rx="7" ry="13" />
                                <ellipse cx="32" cy="46" rx="7" ry="13" />
                                <ellipse cx="18" cy="32" rx="13" ry="7" />
                                <ellipse cx="46" cy="32" rx="13" ry="7" />
                                <ellipse cx="22" cy="22" rx="7" ry="13" transform="rotate(-45 22 22)" />
                                <ellipse cx="42" cy="42" rx="7" ry="13" transform="rotate(-45 42 42)" />
                                <ellipse cx="42" cy="22" rx="7" ry="13" transform="rotate(45 42 22)" />
                                <ellipse cx="22" cy="42" rx="7" ry="13" transform="rotate(45 22 42)" />
                            </g>
                            <circle cx="32" cy="32" r="5" fill="#dfc07b" />
                        </svg>
                        <div>
                            <div class="brand-name-serif">Seri Harmoni</div>
                            <div class="brand-sub-text">Convention and Leisure Centre</div>
                        </div>
                    </div>
                </div>

                <div class="left-content hero-block">
                    <h1 class="hero-title">Transport Department<br />Management System</h1>
                    <div class="hero-tag">TDMS &bull; Seri Harmoni</div>
                    <p class="hero-desc">
                        Effortlessly managing shuttle routes, trip schedules, vehicle assignments,
                        and passenger bookings across our convention and resort complex.
                    </p>
                </div>

                <div class="left-content">
                    <div class="feature-strip">
                        <div class="feature-item">
                            <i class="bi bi-clock"></i>
                            <span>Real-Time Fleet<br />Scheduling</span>
                        </div>
                        <div class="feature-item">
                            <i class="bi bi-bus-front"></i>
                            <span>Automated Driver &amp;<br />Vehicle Assignments</span>
                        </div>
                        <div class="feature-item">
                            <i class="bi bi-person-check"></i>
                            <span>Seamless Passenger<br />Seat Reservations</span>
                        </div>
                    </div>
                    <div class="left-footer">
                        &copy; 2027 Seri Harmoni Convention and Leisure Centre. All rights reserved.
                    </div>
                </div>
            </section>

            <!-- PANEL KANAN -->
            <section class="login-right">
                <div class="top-help">
                    Need assistance? <a href="mailto:transport@seriharmoni.com">Contact Transport Office</a>
                </div>

                <div class="login-card">
                    <div class="card-brand">
                        <svg class="card-logo-sm" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
                            <g stroke="#c6a154" stroke-width="2.2" fill="none">
                                <ellipse cx="32" cy="18" rx="7" ry="13" />
                                <ellipse cx="32" cy="46" rx="7" ry="13" />
                                <ellipse cx="18" cy="32" rx="13" ry="7" />
                                <ellipse cx="46" cy="32" rx="13" ry="7" />
                                <ellipse cx="22" cy="22" rx="7" ry="13" transform="rotate(-45 22 22)" />
                                <ellipse cx="42" cy="42" rx="7" ry="13" transform="rotate(-45 42 42)" />
                                <ellipse cx="42" cy="22" rx="7" ry="13" transform="rotate(45 42 22)" />
                                <ellipse cx="22" cy="42" rx="7" ry="13" transform="rotate(45 22 42)" />
                            </g>
                            <circle cx="32" cy="32" r="5" fill="#c6a154" />
                        </svg>
                        <div class="card-brand-text">SERI HARMONI</div>
                    </div>

                    <h2 class="card-title">Sign In to TDMS</h2>
                    <p class="card-subtitle">Please enter your credentials to access the system</p>

                    <div class="role-tabs">
                        <button type="button" class="role-tab active" onclick="selectRole('Admin', this)">
                            <i class="bi bi-person"></i> Admin / Coordinator
                        </button>
                        <button type="button" class="role-tab" onclick="selectRole('Driver', this)">
                            <i class="bi bi-compass"></i> Driver
                        </button>
                        <button type="button" class="role-tab" onclick="selectRole('Passenger', this)">
                            <i class="bi bi-people"></i> Passenger / Guest
                        </button>
                    </div>

                    <asp:Label ID="lblError" runat="server" CssClass="login-error" Visible="false"></asp:Label>

                    <label class="field-label" for="txtEmail">Email Address or Username</label>
                    <div class="input-wrap">
                        <i class="bi bi-envelope input-icon-left"></i>
                        <asp:TextBox ID="txtEmail" runat="server" ClientIDMode="Static" CssClass="tdms-input"
                            placeholder="fathi.coordinator@seriharmoni.com"></asp:TextBox>
                    </div>

                    <label class="field-label" for="txtPassword">Password</label>
                    <div class="input-wrap">
                        <i class="bi bi-lock input-icon-left"></i>
                        <asp:TextBox ID="txtPassword" runat="server" ClientIDMode="Static" TextMode="Password"
                            CssClass="tdms-input" placeholder="Enter your password"></asp:TextBox>
                        <button type="button" class="btn-eye" onclick="togglePassword()" title="Show / Hide password">
                            <i id="eyeIcon" class="bi bi-eye"></i>
                        </button>
                    </div>

                    <div class="remember-row">
                        <label class="tdms-check" for="chkRemember">
                            <asp:CheckBox ID="chkRemember" runat="server" ClientIDMode="Static" />
                            <span>Remember me on this device</span>
                        </label>
                        <a href="#" class="tdms-link">Forgot password?</a>
                    </div>

                    <asp:LinkButton ID="btnSignIn" runat="server" CssClass="btn-signin" OnClick="btnSignIn_Click">
                        <span>Sign In</span>
                        <i class="bi bi-arrow-right ms-2"></i>
                    </asp:LinkButton>

                    <div class="card-bottom-note">
                        Authorized access only. By signing in, you agree to the
                        <a href="#" class="tdms-link">Seri Harmoni IT Policy.</a>
                        <div class="card-bottom-register">
                            New passenger? <a href="#" class="tdms-link">Register for an account</a>
                        </div>
                    </div>
                </div>
            </section>

        </div>
    </form>

    <script>
// @ts-nocheck
function selectRole(role, btn) {
    document.querySelectorAll('.role-tab').forEach(function (tab) {
        tab.classList.remove('active');
    });
    btn.classList.add('active');
    document.getElementById('hfRole').value = role;

    var emailBox = document.getElementById('txtEmail');
    if (role === 'Admin') {
        emailBox.placeholder = 'fathi.coordinator@seriharmoni.com';
    } else if (role === 'Driver') {
        emailBox.placeholder = 'driver.syahmi@seriharmoni.com';
    } else {
        emailBox.placeholder = 'azlan.salleh@email.com';
    }
}

function togglePassword() {
    var pwd = document.getElementById('txtPassword');
    var icon = document.getElementById('eyeIcon');
    if (pwd.type === 'password') {
        pwd.type = 'text';
        icon.classList.remove('bi-eye');
        icon.classList.add('bi-eye-slash');
    } else {
        pwd.type = 'password';
        icon.classList.remove('bi-eye-slash');
        icon.classList.add('bi-eye');
    }
}
    </script>
</body>
</html>