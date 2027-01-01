using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace FinalAssignmentWAD
{
    public partial class VehicleAssignment : Page
    {
        private const string SessionKey = "TDMS_VehicleAssignments_Demo";

        [Serializable]
        private class AssignmentItem
        {
            public string AssignmentId { get; set; }
            public string TripCode { get; set; }
            public string VehicleName { get; set; }
            public string PlateNumber { get; set; }
            public string VehicleType { get; set; }
            public string DriverName { get; set; }
            public string DriverPhone { get; set; }
            public string RouteCode { get; set; }
            public string RouteName { get; set; }
            public string TripDate { get; set; }
            public string TripTime { get; set; }
            public int AssignedSeats { get; set; }
            public int TotalSeats { get; set; }
            public string Status { get; set; }
            public string Notes { get; set; }

            public string DriverInitials
            {
                get
                {
                    if (string.IsNullOrWhiteSpace(DriverName)) return "DR";
                    string[] parts = DriverName.Trim().Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                    if (parts.Length == 1) return parts[0].Substring(0, Math.Min(2, parts[0].Length)).ToUpper();
                    return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpper();
                }
            }

            public string TripDateDisplay
            {
                get
                {
                    DateTime dt;
                    if (DateTime.TryParseExact(TripDate, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out dt))
                    {
                        return dt.ToString("dd MMM yyyy", CultureInfo.InvariantCulture);
                    }
                    return TripDate;
                }
            }

            public int CapacityPercent
            {
                get
                {
                    if (TotalSeats <= 0) return 0;
                    int pct = (int)Math.Round((double)AssignedSeats * 100.0 / TotalSeats);
                    return Math.Max(0, Math.Min(100, pct));
                }
            }

            public string StatusCss
            {
                get
                {
                    switch (Status)
                    {
                        case "On Duty": return "status-active";
                        case "Scheduled": return "status-scheduled";
                        case "Standby": return "status-pending";
                        case "Completed": return "status-completed";
                        case "Maintenance": return "status-cancelled";
                        default: return "status-scheduled";
                    }
                }
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindAll();
            }
        }

        // Step 3 nanti: gantikan sumber Session ini dengan query SQL Server
        private List<AssignmentItem> GetAssignments()
        {
            var list = Session[SessionKey] as List<AssignmentItem>;
            if (list == null)
            {
                list = new List<AssignmentItem>
                {
                    new AssignmentItem
                    {
                        AssignmentId = "VA-2027-001",
                        TripCode = "TRP-101",
                        VehicleName = "Toyota HiAce 14-Seater",
                        PlateNumber = "WC 8821 K",
                        VehicleType = "Shuttle Van",
                        DriverName = "Syahmi Hakim",
                        DriverPhone = "012-445 8120",
                        RouteCode = "R-01",
                        RouteName = "Main Lobby → KL Sentral",
                        TripDate = "2027-01-02",
                        TripTime = "08:30",
                        AssignedSeats = 12,
                        TotalSeats = 14,
                        Status = "On Duty",
                        Notes = "Morning commuter shuttle"
                    },
                    new AssignmentItem
                    {
                        AssignmentId = "VA-2027-002",
                        TripCode = "TRP-102",
                        VehicleName = "Scania Touring 40-Seater",
                        PlateNumber = "VDT 4019",
                        VehicleType = "Coach Bus",
                        DriverName = "Hafiz Roslan",
                        DriverPhone = "019-332 7741",
                        RouteCode = "R-02",
                        RouteName = "Convention Hall → KLIA Terminal 1",
                        TripDate = "2027-01-02",
                        TripTime = "10:00",
                        AssignedSeats = 34,
                        TotalSeats = 40,
                        Status = "Scheduled",
                        Notes = "International conference group"
                    },
                    new AssignmentItem
                    {
                        AssignmentId = "VA-2027-003",
                        TripCode = "TRP-103",
                        VehicleName = "Hino RM2 32-Seater",
                        PlateNumber = "WQP 7732",
                        VehicleType = "Shuttle Bus",
                        DriverName = "Rizal Ahmad",
                        DriverPhone = "017-610 2934",
                        RouteCode = "R-03",
                        RouteName = "Resort Wing → City Centre",
                        TripDate = "2027-01-02",
                        TripTime = "14:15",
                        AssignedSeats = 18,
                        TotalSeats = 32,
                        Status = "On Duty",
                        Notes = "Hourly guest loop"
                    },
                    new AssignmentItem
                    {
                        AssignmentId = "VA-2027-004",
                        TripCode = "TRP-104",
                        VehicleName = "Toyota Vellfire 7-Seater",
                        PlateNumber = "VHG 5510",
                        VehicleType = "MPV",
                        DriverName = "Zulhilmi Nasir",
                        DriverPhone = "013-889 4502",
                        RouteCode = "R-04",
                        RouteName = "Main Lobby → Golf Club",
                        TripDate = "2027-01-03",
                        TripTime = "09:00",
                        AssignedSeats = 5,
                        TotalSeats = 7,
                        Status = "Standby",
                        Notes = "VIP hospitality transfer"
                    },
                    new AssignmentItem
                    {
                        AssignmentId = "VA-2027-005",
                        TripCode = "TRP-105",
                        VehicleName = "Nissan Urvan NV350",
                        PlateNumber = "BPL 2198",
                        VehicleType = "Shuttle Van",
                        DriverName = "Farid Iskandar",
                        DriverPhone = "016-771 9033",
                        RouteCode = "R-01",
                        RouteName = "Main Lobby → KL Sentral",
                        TripDate = "2027-01-03",
                        TripTime = "16:30",
                        AssignedSeats = 0,
                        TotalSeats = 14,
                        Status = "Maintenance",
                        Notes = "Scheduled brake inspection"
                    }
                };
                Session[SessionKey] = list;
            }
            return list;
        }

        private void BindAll()
        {
            List<AssignmentItem> all = GetAssignments();

            // Kira KPI daripada semua rekod
            lblTotalFleet.Text = all.Count.ToString();
            lblActiveCount.Text = all.Count(x => x.Status == "On Duty").ToString();
            lblScheduledCount.Text = all.Count(x => x.Status == "Scheduled" || x.Status == "Standby").ToString();
            lblMaintenanceCount.Text = all.Count(x => x.Status == "Maintenance").ToString();

            // Tapis ikut carian & dropdown
            string keyword = txtSearch.Text.Trim().ToLowerInvariant();
            string statusFilter = ddlFilterStatus.SelectedValue;
            string typeFilter = ddlFilterType.SelectedValue;

            IEnumerable<AssignmentItem> query = all;

            if (!string.IsNullOrEmpty(keyword))
            {
                query = query.Where(x =>
                    x.AssignmentId.ToLowerInvariant().Contains(keyword) ||
                    x.TripCode.ToLowerInvariant().Contains(keyword) ||
                    x.VehicleName.ToLowerInvariant().Contains(keyword) ||
                    x.PlateNumber.ToLowerInvariant().Contains(keyword) ||
                    x.DriverName.ToLowerInvariant().Contains(keyword) ||
                    x.RouteCode.ToLowerInvariant().Contains(keyword) ||
                    x.RouteName.ToLowerInvariant().Contains(keyword));
            }

            if (!string.IsNullOrEmpty(statusFilter))
            {
                query = query.Where(x => x.Status == statusFilter);
            }

            if (!string.IsNullOrEmpty(typeFilter))
            {
                query = query.Where(x => x.VehicleType == typeFilter);
            }

            List<AssignmentItem> filtered = query.ToList();
            rptAssignments.DataSource = filtered;
            rptAssignments.DataBind();

            pnlEmpty.Visible = (filtered.Count == 0);
            lblRowCount.Text = "Showing " + filtered.Count + " of " + all.Count + " assignments";
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            pnlNotice.Visible = false;
            BindAll();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = string.Empty;
            ddlFilterStatus.SelectedIndex = 0;
            ddlFilterType.SelectedIndex = 0;
            pnlNotice.Visible = false;
            BindAll();
        }

        protected void btnOpenNew_Click(object sender, EventArgs e)
        {
            hfEditId.Value = string.Empty;
            litModalTitle.Text = "Assign Vehicle & Driver";
            pnlModalError.Visible = false;

            txtTripCode.Text = string.Empty;
            ddlStatus.SelectedValue = "Scheduled";
            ddlVehicle.SelectedIndex = 0;
            ddlDriver.SelectedIndex = 0;
            ddlRoute.SelectedIndex = 0;
            txtTripDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            txtTripTime.Text = "09:00";
            txtSeats.Text = "0";
            txtNotes.Text = string.Empty;

            OpenModal();
        }

        protected void rptAssignments_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            string id = Convert.ToString(e.CommandArgument);
            List<AssignmentItem> list = GetAssignments();
            AssignmentItem item = list.FirstOrDefault(x => x.AssignmentId == id);
            if (item == null) return;

            if (e.CommandName == "EditItem")
            {
                hfEditId.Value = item.AssignmentId;
                litModalTitle.Text = "Edit Assignment (" + item.AssignmentId + ")";
                pnlModalError.Visible = false;

                txtTripCode.Text = item.TripCode;
                SafeSelect(ddlStatus, item.Status);
                SafeSelect(ddlVehicle, item.VehicleName + "|" + item.PlateNumber + "|" + item.VehicleType + "|" + item.TotalSeats);
                SafeSelect(ddlDriver, item.DriverName + "|" + item.DriverPhone);
                SafeSelect(ddlRoute, item.RouteCode + "|" + item.RouteName);
                txtTripDate.Text = item.TripDate;
                txtTripTime.Text = item.TripTime;
                txtSeats.Text = item.AssignedSeats.ToString();
                txtNotes.Text = item.Notes;

                OpenModal();
            }
            else if (e.CommandName == "DeleteItem")
            {
                list.Remove(item);
                Session[SessionKey] = list;
                ShowNotice("Assignment <strong>" + id + "</strong> removed.", "warning");
                BindAll();
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string tripCode = txtTripCode.Text.Trim().ToUpperInvariant();
            if (string.IsNullOrEmpty(tripCode))
            {
                ShowModalError("Please enter a Trip Code (e.g. TRP-106).");
                return;
            }

            if (string.IsNullOrEmpty(txtTripDate.Text) || string.IsNullOrEmpty(txtTripTime.Text))
            {
                ShowModalError("Please select both trip date and departure time.");
                return;
            }

            string[] vParts = ddlVehicle.SelectedValue.Split('|');
            string[] dParts = ddlDriver.SelectedValue.Split('|');
            string[] rParts = ddlRoute.SelectedValue.Split('|');

            int totalSeats = int.Parse(vParts[3]);
            int seats;
            if (!int.TryParse(txtSeats.Text.Trim(), out seats) || seats < 0)
            {
                seats = 0;
            }

            if (seats > totalSeats)
            {
                ShowModalError("Assigned seats (" + seats + ") cannot exceed vehicle capacity (" + totalSeats + " seats).");
                return;
            }

            List<AssignmentItem> list = GetAssignments();
            string editId = hfEditId.Value;

            if (string.IsNullOrEmpty(editId))
            {
                string newId = GenerateNextId(list);
                list.Insert(0, new AssignmentItem
                {
                    AssignmentId = newId,
                    TripCode = tripCode,
                    VehicleName = vParts[0],
                    PlateNumber = vParts[1],
                    VehicleType = vParts[2],
                    DriverName = dParts[0],
                    DriverPhone = dParts[1],
                    RouteCode = rParts[0],
                    RouteName = rParts[1],
                    TripDate = txtTripDate.Text,
                    TripTime = txtTripTime.Text,
                    AssignedSeats = seats,
                    TotalSeats = totalSeats,
                    Status = ddlStatus.SelectedValue,
                    Notes = txtNotes.Text.Trim()
                });
                ShowNotice("New assignment <strong>" + newId + "</strong> added.", "success");
            }
            else
            {
                AssignmentItem existing = list.FirstOrDefault(x => x.AssignmentId == editId);
                if (existing != null)
                {
                    existing.TripCode = tripCode;
                    existing.VehicleName = vParts[0];
                    existing.PlateNumber = vParts[1];
                    existing.VehicleType = vParts[2];
                    existing.DriverName = dParts[0];
                    existing.DriverPhone = dParts[1];
                    existing.RouteCode = rParts[0];
                    existing.RouteName = rParts[1];
                    existing.TripDate = txtTripDate.Text;
                    existing.TripTime = txtTripTime.Text;
                    existing.AssignedSeats = seats;
                    existing.TotalSeats = totalSeats;
                    existing.Status = ddlStatus.SelectedValue;
                    existing.Notes = txtNotes.Text.Trim();
                    ShowNotice("Assignment <strong>" + editId + "</strong> updated.", "success");
                }
            }

            Session[SessionKey] = list;
            BindAll();
        }

        private string GenerateNextId(List<AssignmentItem> list)
        {
            int max = 0;
            foreach (AssignmentItem item in list)
            {
                string[] parts = item.AssignmentId.Split('-');
                int num;
                if (parts.Length == 3 && int.TryParse(parts[2], out num) && num > max)
                {
                    max = num;
                }
            }
            return "VA-2027-" + (max + 1).ToString("D3");
        }

        private void SafeSelect(DropDownList ddl, string value)
        {
            ListItem found = ddl.Items.FindByValue(value);
            if (found != null)
            {
                ddl.ClearSelection();
                found.Selected = true;
            }
        }

        private void ShowNotice(string message, string type)
        {
            pnlNotice.Visible = true;
            pnlNotice.CssClass = "alert va-alert alert-" + type + " alert-dismissible fade show";
            lblNotice.Text = message;
        }

        private void ShowModalError(string message)
        {
            pnlModalError.Visible = true;
            lblModalError.Text = message;
            OpenModal();
        }

        private void OpenModal()
        {
            string script = "window.addEventListener('DOMContentLoaded', function () { " +
                            "var el = document.getElementById('assignModal'); " +
                            "if (el) { new bootstrap.Modal(el).show(); } });";
            ClientScript.RegisterStartupScript(this.GetType(), "OpenAssignModal", script, true);
        }
    }
}