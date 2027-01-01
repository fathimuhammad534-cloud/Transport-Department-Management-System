using System;
using System.Data.SqlClient;
using System.Web.UI;
using FinalAssignmentWAD.Models;

namespace FinalAssignmentWAD
{
    public partial class Login : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                lblError.Visible = false;
            }
        }

        protected void btnSignIn_Click(object sender, EventArgs e)
        {
            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text;

            if (string.IsNullOrEmpty(email) || string.IsNullOrEmpty(password))
            {
                ShowError("Please enter both email and password.");
                return;
            }

            try
            {
                using (SqlConnection conn = DbHelper.CreateConnection())
                using (SqlCommand cmd = new SqlCommand(
                    @"SELECT UserId, FullName, Email, PasswordSalt, PasswordHash, Role, PassengerType, IsActive
                      FROM dbo.Users
                      WHERE Email = @Email;", conn))
                {
                    cmd.Parameters.AddWithValue("@Email", email);
                    conn.Open();

                    using (SqlDataReader reader = cmd.ExecuteReader())
                    {
                        if (!reader.Read())
                        {
                            ShowError("Invalid email or password.");
                            return;
                        }

                        bool isActive = Convert.ToBoolean(reader["IsActive"]);
                        if (!isActive)
                        {
                            ShowError("Your account is inactive. Please contact the administrator.");
                            return;
                        }

                        string salt = reader["PasswordSalt"].ToString();
                        string storedHash = reader["PasswordHash"].ToString();

                        if (!DbHelper.VerifyPassword(salt, password, storedHash))
                        {
                            ShowError("Invalid email or password.");
                            return;
                        }

                        string role = reader["Role"].ToString().Trim();

                        // Simpan sesi pengguna (laraskan nama key jika Site.Master guna nama lain)
                        Session["UserId"] = Convert.ToInt32(reader["UserId"]);
                        Session["UserName"] = reader["FullName"].ToString();
                        Session["UserEmail"] = reader["Email"].ToString();
                        Session["UserRole"] = role;
                        Session["PassengerType"] = reader["PassengerType"] == DBNull.Value
                            ? string.Empty
                            : reader["PassengerType"].ToString();

                        if (string.Equals(role, "Passenger", StringComparison.OrdinalIgnoreCase))
                        {
                            Response.Redirect("Bookings.aspx");
                        }
                        else
                        {
                            Response.Redirect("VehicleAssignment.aspx");
                        }
                    }
                }
            }
            catch (SqlException)
            {
                ShowError("Unable to connect to the database. Please ensure LocalDB is running.");
            }
        }

        private void ShowError(string message)
        {
            lblError.Text = message;
            lblError.Visible = true;
        }
    }
}