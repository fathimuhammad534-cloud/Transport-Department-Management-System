using System;
using System.Web.UI;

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
            // Step 2: Belum sambung SQL Server lagi.
            // Buat sementara waktu, tekan Sign In terus masuk ke modul utama untuk test UI.
            Response.Redirect("VehicleAssignment.aspx");
        }
    }
}