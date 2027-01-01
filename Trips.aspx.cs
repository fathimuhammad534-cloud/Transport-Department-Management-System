using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace FinalAssignmentWAD
{
    public partial class Trips : Page
    {
        private const string SessionKey = "TDMS_TripSchedules_Demo";

        [Serializable]
        private class TripItem
        {
            public string TripCode { get; set; }
            public string RouteCode { get; set; }
            public string RouteName { get; set; }
            public string TripDate { get; set; }
            public string DepartureTime { get; set; }
            public string ArrivalTime { get; set; }
            public string DepartureBay { get; set; }
            public string VehicleName { get; set; }
            public string PlateNumber { get; set; }
            public string DriverName { get; set; }
            public int BookedSeats { get; set; }
            public int TotalSeats { get; set; }
            public string Status { get; set; }
            public string Remarks { get; set; }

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

            public string TimeRangeDisplay
            {
                get { return DepartureTime + " – " + ArrivalTime; }
            }

            public string VehicleDisplay
            {
                get
                {
                    if (string.IsNullOrWhiteSpace(VehicleName) || VehicleName == "Unassigned")
                    {
                        return "Pending vehicle";
                    }
                    return VehicleName + " (" + PlateNumber + ")";
                }
            }

            public string DriverDisplay
            {
                get
                {
                    if (string.IsNullOrWhiteSpace(DriverName) || DriverName == "Unassigned")
                    {
                        return "Driver not assigned";
                    }
                    return "Driver: " + DriverName;
                }
            }

            public string RemarksDisplay
            {
                get
                {
                    return string.IsNullOrWhiteSpace(Remarks) ? "Regular scheduled service" : Remarks;
                }
            }

            public string SeatSummary
            {
                get
                {
                    if (TotalSeats <= 0) return "No fleet yet";
                    return BookedSeats + " / " + TotalSeats + " seats";
                }
            }

            public int OccupancyPercent
            {
                get
                {
                    if (TotalSeats <= 0) return 0;
                    int pct = (int)Math.Round((double)BookedSeats * 100.0 / TotalSeats);
                    return Math.Max(0, Math.Min(100, pct));
                }
            }

            public string StatusCss
            {
                get
                {
                    switch (Status)
                    {
                        case "On Time": return "status-ontime";
                        case "In Transit": return "status-transit";
                        case "Scheduled": return "status-scheduled";
                        case "Delayed": return "status-pending";
                        case "Completed": return "status-completed";
                        case "Cancelled": return "status-cancelled";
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
        private List<TripItem> GetTrips()
        {
            var list = Session[SessionKey] as List<TripItem>;
            if (list == null)
            {
                list = new List<TripItem>
                {
                    new TripItem
                    {
                        TripCode = "TRP-101",
                        RouteCode = "R-01",
                        RouteName = "Main Lobby → KL Sentral",
                        TripDate = "2027-01-02",
                        DepartureTime = "08:30",
                        ArrivalTime = "09:05",
                        DepartureBay = "Bay A1",
                        VehicleName = "Toyota HiAce 14-Seater",
                        PlateNumber = "WC 8821 K",
                        DriverName = "Syahmi Hakim",
                        BookedSeats = 12,
                        TotalSeats = 14,
                        Status = "In Transit",
                        Remarks = "Morning commuter shuttle"
                    },
                    new TripItem
                    {
                        TripCode = "TRP-102",
                        RouteCode = "R-02",
                        RouteName = "Convention Hall → KLIA Terminal 1",
                        TripDate = "2027-01-02",
                        DepartureTime = "10:00",
                        ArrivalTime = "10:55",
                        DepartureBay = "VIP Bay 1",
                        VehicleName = "Scania Touring 40-Seater",
                        PlateNumber = "VDT 4019",
                        DriverName = "Hafiz Roslan",
                        BookedSeats = 34,
                        TotalSeats = 40,
                        Status = "Scheduled",
                        Remarks = "International conference group"
                    },
                    new TripItem
                    {
                        TripCode = "TRP-103",
                        RouteCode = "R-03",
                        RouteName = "Resort Wing → City Centre",
                        TripDate = "2027-01-02",
                        DepartureTime = "14:15",
                        ArrivalTime = "14:45",
                        DepartureBay = "Bay B2",
                        VehicleName = "Hino RM2 32-Seater",
                        PlateNumber = "WQP 7732",
                        DriverName = "Rizal Ahmad",
                        BookedSeats = 18,
                        TotalSeats = 32,
                        Status = "On Time",
                        Remarks = "Afternoon guest city loop"
                    },
                    new TripItem
                    {
                        TripCode = "TRP-104",
                        RouteCode = "R-04",
                        RouteName = "Main Lobby → Golf Club",
                        TripDate = "2027-01-03",
                        DepartureTime = "09:00",
                        ArrivalTime = "09:12",
                        DepartureBay = "Bay A2",
                        VehicleName = "Toyota Vellfire 7-Seater",
                        PlateNumber = "VHG 5510",
                        DriverName = "Zulhilmi Nasir",
                        BookedSeats = 5,
                        TotalSeats = 7,
                        Status = "Scheduled",
                        Remarks = "VIP hospitality transfer"
                    },
                    new TripItem
                    {
                        TripCode = "TRP-105",
                        RouteCode = "R-01",
                        RouteName = "Main Lobby → KL Sentral",
                        TripDate = "2027-01-03",
                        DepartureTime = "16:30",
                        ArrivalTime = "17:05",
                        DepartureBay = "Bay A1",
                        VehicleName = "Nissan Urvan NV350",
                        PlateNumber = "BPL 2198",
                        DriverName = "Farid Iskandar",
                        BookedSeats = 0,
                        TotalSeats = 14,
                        Status = "Cancelled",
                        Remarks = "Vehicle BPL 2198 under brake inspection"
                    },
                    new TripItem
                    {
                        TripCode = "TRP-106",
                        RouteCode = "R-02",
                        RouteName = "Convention Hall → KLIA Terminal 1",
                        TripDate = "2027-01-02",
                        DepartureTime = "07:00",
                        ArrivalTime = "07:55",
                        DepartureBay = "VIP Bay 1",
                        VehicleName = "Scania Touring 40-Seater",
                        PlateNumber = "VDT 4019",
                        DriverName = "Hafiz Roslan",
                        BookedSeats = 28,
                        TotalSeats = 40,
                        Status = "Completed",
                        Remarks = "Early airport departure completed"
                    }
                };
                Session[SessionKey] = list;
            }
            return list;
        }

        private void BindAll()
        {
            List<TripItem> all = GetTrips();

            // Kira KPI daripada semua rekod
            lblTotalTrips.Text = all.Count.ToString();
            lblScheduledCount.Text = all.Count(x => x.Status == "Scheduled").ToString();
            lblActiveCount.Text = all.Count(x => x.Status == "On Time" || x.Status == "In Transit").ToString();
            lblDisruptedCount.Text = all.Count(x => x.Status == "Delayed" || x.Status == "Cancelled").ToString();

            // Tapis ikut carian, tarikh, laluan & status
            string keyword = txtSearch.Text.Trim().ToLowerInvariant();
            string dateFilter = txtFilterDate.Text.Trim();
            string routeFilter = ddlFilterRoute.SelectedValue;
            string statusFilter = ddlFilterStatus.SelectedValue;

            IEnumerable<TripItem> query = all;

            if (!string.IsNullOrEmpty(keyword))
            {
                query = query.Where(x =>
                    x.TripCode.ToLowerInvariant().Contains(keyword) ||
                    x.RouteCode.ToLowerInvariant().Contains(keyword) ||
                    x.RouteName.ToLowerInvariant().Contains(keyword) ||
                    x.DepartureBay.ToLowerInvariant().Contains(keyword) ||
                    x.VehicleName.ToLowerInvariant().Contains(keyword) ||
                    x.PlateNumber.ToLowerInvariant().Contains(keyword) ||
                    x.DriverName.ToLowerInvariant().Contains(keyword));
            }

            if (!string.IsNullOrEmpty(dateFilter))
            {
                query = query.Where(x => x.TripDate == dateFilter);
            }

            if (!string.IsNullOrEmpty(routeFilter))
            {
                query = query.Where(x => x.RouteCode == routeFilter);
            }

            if (!string.IsNullOrEmpty(statusFilter))
            {
                query = query.Where(x => x.Status == statusFilter);
            }

            List<TripItem> filtered = query
                .OrderBy(x => x.TripDate)
                .ThenBy(x => x.DepartureTime)
                .ToList();

            rptTrips.DataSource = filtered;
            rptTrips.DataBind();

            pnlEmpty.Visible = (filtered.Count == 0);
            lblRowCount.Text = "Showing " + filtered.Count + " of " + all.Count + " trip schedules";
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            pnlNotice.Visible = false;
            BindAll();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = string.Empty;
            txtFilterDate.Text = string.Empty;
            ddlFilterRoute.SelectedIndex = 0;
            ddlFilterStatus.SelectedIndex = 0;
            pnlNotice.Visible = false;
            BindAll();
        }

        protected void btnOpenNew_Click(object sender, EventArgs e)
        {
            hfEditCode.Value = string.Empty;
            litModalTitle.Text = "Schedule New Trip";
            pnlModalError.Visible = false;

            txtTripCode.Text = GenerateNextCode(GetTrips());
            txtTripCode.ReadOnly = false;
            txtTripCode.CssClass = "form-control";

            txtDepartureBay.Text = "Bay A1";
            ddlStatus.SelectedValue = "Scheduled";
            ddlRoute.SelectedIndex = 0;
            txtTripDate.Text = DateTime.Today.ToString("yyyy-MM-dd");
            txtDepartureTime.Text = "09:00";
            txtArrivalTime.Text = "09:35";
            ddlVehicle.SelectedIndex = 0;
            ddlDriver.SelectedIndex = 0;
            txtBookedSeats.Text = "0";
            txtRemarks.Text = string.Empty;

            OpenModal();
        }

        protected void rptTrips_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            string code = Convert.ToString(e.CommandArgument);
            List<TripItem> list = GetTrips();
            TripItem item = list.FirstOrDefault(x => x.TripCode == code);
            if (item == null) return;

            if (e.CommandName == "EditItem")
            {
                hfEditCode.Value = item.TripCode;
                litModalTitle.Text = "Edit Trip Schedule (" + item.TripCode + ")";
                pnlModalError.Visible = false;

                txtTripCode.Text = item.TripCode;
                txtTripCode.ReadOnly = true;
                txtTripCode.CssClass = "form-control bg-light";

                txtDepartureBay.Text = item.DepartureBay;
                SafeSelect(ddlStatus, item.Status);
                SafeSelect(ddlRoute, item.RouteCode + "|" + item.RouteName);
                txtTripDate.Text = item.TripDate;
                txtDepartureTime.Text = item.DepartureTime;
                txtArrivalTime.Text = item.ArrivalTime;
                SafeSelect(ddlVehicle, item.VehicleName + "|" + item.PlateNumber + "|" + item.TotalSeats);
                SafeSelect(ddlDriver, item.DriverName);
                txtBookedSeats.Text = item.BookedSeats.ToString();
                txtRemarks.Text = item.Remarks;

                OpenModal();
            }
            else if (e.CommandName == "DeleteItem")
            {
                list.Remove(item);
                Session[SessionKey] = list;
                ShowNotice("Trip schedule <strong>" + Server.HtmlEncode(code) + "</strong> removed.", "warning");
                BindAll();
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string code = txtTripCode.Text.Trim().ToUpperInvariant();
            string bay = txtDepartureBay.Text.Trim();
            string date = txtTripDate.Text.Trim();
            string depTime = txtDepartureTime.Text.Trim();
            string arrTime = txtArrivalTime.Text.Trim();

            if (string.IsNullOrEmpty(code) || string.IsNullOrEmpty(date) || string.IsNullOrEmpty(depTime) || string.IsNullOrEmpty(arrTime))
            {
                ShowModalError("Please fill in Trip Code, Trip Date, Departure Time, and Arrival Time.");
                return;
            }

            TimeSpan tsDep, tsArr;
            if (TimeSpan.TryParse(depTime, out tsDep) && TimeSpan.TryParse(arrTime, out tsArr))
            {
                if (tsArr <= tsDep)
                {
                    ShowModalError("Estimated Arrival Time must be later than Departure Time.");
                    return;
                }
            }

            if (string.IsNullOrEmpty(bay)) bay = "Main Bay";

            string[] rParts = ddlRoute.SelectedValue.Split('|');
            string[] vParts = ddlVehicle.SelectedValue.Split('|');
            int totalSeats = int.Parse(vParts[2]);

            int bookedSeats;
            if (!int.TryParse(txtBookedSeats.Text.Trim(), out bookedSeats) || bookedSeats < 0)
            {
                bookedSeats = 0;
            }

            if (totalSeats == 0 && bookedSeats > 0)
            {
                ShowModalError("Cannot allocate booked seats while vehicle is Unassigned.");
                return;
            }

            if (totalSeats > 0 && bookedSeats > totalSeats)
            {
                ShowModalError("Booked seats (" + bookedSeats + ") cannot exceed vehicle capacity (" + totalSeats + " seats).");
                return;
            }

            List<TripItem> list = GetTrips();
            string editCode = hfEditCode.Value;

            if (string.IsNullOrEmpty(editCode))
            {
                if (list.Any(x => x.TripCode.Equals(code, StringComparison.OrdinalIgnoreCase)))
                {
                    ShowModalError("Trip Code '" + Server.HtmlEncode(code) + "' already exists. Please use another code.");
                    return;
                }

                list.Add(new TripItem
                {
                    TripCode = code,
                    RouteCode = rParts[0],
                    RouteName = rParts[1],
                    TripDate = date,
                    DepartureTime = depTime,
                    ArrivalTime = arrTime,
                    DepartureBay = bay,
                    VehicleName = vParts[0],
                    PlateNumber = vParts[1],
                    DriverName = ddlDriver.SelectedValue,
                    BookedSeats = bookedSeats,
                    TotalSeats = totalSeats,
                    Status = ddlStatus.SelectedValue,
                    Remarks = txtRemarks.Text.Trim()
                });
                ShowNotice("New trip schedule <strong>" + Server.HtmlEncode(code) + "</strong> added.", "success");
            }
            else
            {
                TripItem existing = list.FirstOrDefault(x => x.TripCode == editCode);
                if (existing != null)
                {
                    existing.RouteCode = rParts[0];
                    existing.RouteName = rParts[1];
                    existing.TripDate = date;
                    existing.DepartureTime = depTime;
                    existing.ArrivalTime = arrTime;
                    existing.DepartureBay = bay;
                    existing.VehicleName = vParts[0];
                    existing.PlateNumber = vParts[1];
                    existing.DriverName = ddlDriver.SelectedValue;
                    existing.BookedSeats = bookedSeats;
                    existing.TotalSeats = totalSeats;
                    existing.Status = ddlStatus.SelectedValue;
                    existing.Remarks = txtRemarks.Text.Trim();
                    ShowNotice("Trip schedule <strong>" + Server.HtmlEncode(editCode) + "</strong> updated.", "success");
                }
            }

            Session[SessionKey] = list;
            BindAll();
        }

        private string GenerateNextCode(List<TripItem> list)
        {
            int max = 100;
            foreach (TripItem item in list)
            {
                string[] parts = item.TripCode.Split('-');
                int num;
                if (parts.Length == 2 && int.TryParse(parts[1], out num) && num > max)
                {
                    max = num;
                }
            }
            return "TRP-" + (max + 1);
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
            pnlNotice.CssClass = "alert tr-alert alert-" + type + " alert-dismissible fade show";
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
                            "var el = document.getElementById('tripModal'); " +
                            "if (el) { new bootstrap.Modal(el).show(); } });";
            ClientScript.RegisterStartupScript(this.GetType(), "OpenTripModal", script, true);
        }
    }
}