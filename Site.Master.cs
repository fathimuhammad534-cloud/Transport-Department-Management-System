using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace FinalAssignmentWAD
{
    public partial class Site : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["UserId"] == null)
            {
                Response.Redirect("~/Login.aspx");
                return;
            }

            if (!IsPostBack)
            {
                string userName = Session["UserName"] != null ? Session["UserName"].ToString() : "User";
                string userRole = Session["UserRole"] != null ? Session["UserRole"].ToString() : "";

                lblUserDisplay.Text = string.IsNullOrEmpty(userRole)
                    ? Server.HtmlEncode(userName)
                    : Server.HtmlEncode(string.Format("{0} ({1})", userName, userRole));
            }
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon();
            Response.Redirect("~/Login.aspx");
        }
    }
}