using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace FinalAssignmentWAD
{
    public partial class Routes : Page
    {
        private const string SessionKey = "TDMS_ShuttleRoutes_Demo";

        [Serializable]
        private class RouteItem
        {
            public string RouteCode { get; set; }
            public string Origin { get; set; }
            public string Destination { get; set; }
            public string Category { get; set; }
            public string Stops { get; set; }
            public double DistanceKm { get; set; }
            public int DurationMins { get; set; }
            public string Frequency { get; set; }
            public string OperatingHours { get; set; }
            public double Fare { get; set; }
            public string Status { get; set; }

            public string RouteName
            {
                get { return Origin + " → " + Destination; }
            }

            public string StopCountText
            {
                get
                {
                    if (string.IsNullOrWhiteSpace(Stops)) return "2 stops";
                    int count = Stops.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries).Length;
                    return count + (count == 1 ? " stop" : " stops");
                }
            }

            public string DistanceDisplay
            {
                get { return DistanceKm.ToString("0.0", CultureInfo.InvariantCulture) + " km"; }
            }

            public string DurationDisplay
            {
                get { return "~" + DurationMins + " mins"; }
            }

            public string FareDisplay
            {
                get
                {
                    if (Fare <= 0) return "Complimentary";
                    return "RM " + Fare.ToString("0.00", CultureInfo.InvariantCulture);
                }
            }

            public string FareCss
            {
                get { return Fare <= 0 ? "rt-fare-free" : "rt-fare-paid"; }
            }

            public string StatusCss
            {
                get
                {
                    switch (Status)
                    {
                        case "Active": return "status-active";
                        case "Peak Only": return "status-transit";
                        case "Seasonal": return "status-scheduled";
                        case "Maintenance": return "status-pending";
                        case "Inactive": return "status-cancelled";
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
        private List<RouteItem> GetRoutes()
        {
            var list = Session[SessionKey] as List<RouteItem>;
            if (list == null)
            {
                list = new List<RouteItem>
                {
                    new RouteItem
                    {
                        RouteCode = "R-01",
                        Origin = "Main Lobby",
                        Destination = "KL Sentral",
                        Category = "Commuter Link",
                        Stops = "Main Lobby, East Wing Drop-Off, Bangsar South, KL Sentral",
                        DistanceKm = 18.5,
                        DurationMins = 35,
                        Frequency = "Every 30 mins",
                        OperatingHours = "06:00 – 23:00",
                        Fare = 0.00,
                        Status = "Active"
                    },
                    new RouteItem
                    {
                        RouteCode = "R-02",
                        Origin = "Convention Hall",
                        Destination = "KLIA Terminal 1",
                        Category = "Airport Transfer",
                        Stops = "Convention Hall, VIP Porte-Cochère, KLIA Terminal 1",
                        DistanceKm = 54.0,
                        DurationMins = 55,
                        Frequency = "Every 60 mins",
                        OperatingHours = "05:00 – 22:30",
                        Fare = 25.00,
                        Status = "Active"
                    },
                    new RouteItem
                    {
                        RouteCode = "R-03",
                        Origin = "Resort Wing",
                        Destination = "City Centre",
                        Category = "City Shuttle",
                        Stops = "Resort Wing, Main Lobby, Pavilion Gate, KLCC Park",
                        DistanceKm = 14.2,
                        DurationMins = 30,
                        Frequency = "Every 45 mins",
                        OperatingHours = "08:00 – 22:00",
                        Fare = 0.00,
                        Status = "Active"
                    },
                    new RouteItem
                    {
                        RouteCode = "R-04",
                        Origin = "Main Lobby",
                        Destination = "Golf Club",
                        Category = "Internal Resort",
                        Stops = "Main Lobby, Clubhouse West, Driving Range, Golf Club",
                        DistanceKm = 4.6,
                        DurationMins = 12,
                        Frequency = "Every 20 mins",
                        OperatingHours = "06:30 – 19:30",
                        Fare = 0.00,
                        Status = "Peak Only"
                    },
                    new RouteItem
                    {
                        RouteCode = "R-05",
                        Origin = "Convention Hall",
                        Destination = "Putrajaya Sentral",
                        Category = "Commuter Link",
                        Stops = "Convention Hall, Cyberjaya Hub, Putrajaya Sentral",
                        DistanceKm = 28.0,
                        DurationMins = 40,
                        Frequency = "Every 90 mins",
                        OperatingHours = "07:00 – 20:00",
                        Fare = 12.00,
                        Status = "Maintenance"
                    }
                };
                Session[SessionKey] = list;
            }
            return list;
        }

        private void BindAll()
        {
            List<RouteItem> all = GetRoutes();

            // Kira KPI daripada semua rekod
            lblTotalRoutes.Text = all.Count.ToString();
            lblActiveRoutes.Text = all.Count(x => x.Status == "Active").ToString();
            lblPeakSeasonal.Text = all.Count(x => x.Status == "Peak Only" || x.Status == "Seasonal").ToString();
            lblSuspendedRoutes.Text = all.Count(x => x.Status == "Maintenance" || x.Status == "Inactive").ToString();

            // Tapis ikut carian & dropdown
            string keyword = txtSearch.Text.Trim().ToLowerInvariant();
            string statusFilter = ddlFilterStatus.SelectedValue;
            string categoryFilter = ddlFilterCategory.SelectedValue;

            IEnumerable<RouteItem> query = all;

            if (!string.IsNullOrEmpty(keyword))
            {
                query = query.Where(x =>
                    x.RouteCode.ToLowerInvariant().Contains(keyword) ||
                    x.Origin.ToLowerInvariant().Contains(keyword) ||
                    x.Destination.ToLowerInvariant().Contains(keyword) ||
                    x.Category.ToLowerInvariant().Contains(keyword) ||
                    x.Stops.ToLowerInvariant().Contains(keyword));
            }

            if (!string.IsNullOrEmpty(statusFilter))
            {
                query = query.Where(x => x.Status == statusFilter);
            }

            if (!string.IsNullOrEmpty(categoryFilter))
            {
                query = query.Where(x => x.Category == categoryFilter);
            }

            List<RouteItem> filtered = query.ToList();
            rptRoutes.DataSource = filtered;
            rptRoutes.DataBind();

            pnlEmpty.Visible = (filtered.Count == 0);
            lblRowCount.Text = "Showing " + filtered.Count + " of " + all.Count + " shuttle routes";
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
            ddlFilterCategory.SelectedIndex = 0;
            pnlNotice.Visible = false;
            BindAll();
        }

        protected void btnOpenNew_Click(object sender, EventArgs e)
        {
            hfEditCode.Value = string.Empty;
            litModalTitle.Text = "Add New Shuttle Route";
            pnlModalError.Visible = false;

            txtRouteCode.Text = GenerateNextCode(GetRoutes());
            txtRouteCode.ReadOnly = false;
            txtRouteCode.CssClass = "form-control";

            ddlCategory.SelectedIndex = 0;
            ddlStatus.SelectedValue = "Active";
            txtOrigin.Text = string.Empty;
            txtDestination.Text = string.Empty;
            txtStops.Text = string.Empty;
            txtDistance.Text = string.Empty;
            txtDuration.Text = string.Empty;
            txtFare.Text = "0";
            txtFrequency.Text = "Every 30 mins";
            txtOperatingHours.Text = "06:00 – 22:00";

            OpenModal();
        }

        protected void rptRoutes_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            string code = Convert.ToString(e.CommandArgument);
            List<RouteItem> list = GetRoutes();
            RouteItem item = list.FirstOrDefault(x => x.RouteCode == code);
            if (item == null) return;

            if (e.CommandName == "EditItem")
            {
                hfEditCode.Value = item.RouteCode;
                litModalTitle.Text = "Edit Shuttle Route (" + item.RouteCode + ")";
                pnlModalError.Visible = false;

                txtRouteCode.Text = item.RouteCode;
                txtRouteCode.ReadOnly = true;
                txtRouteCode.CssClass = "form-control bg-light";

                SafeSelect(ddlCategory, item.Category);
                SafeSelect(ddlStatus, item.Status);
                txtOrigin.Text = item.Origin;
                txtDestination.Text = item.Destination;
                txtStops.Text = item.Stops;
                txtDistance.Text = item.DistanceKm.ToString("0.0", CultureInfo.InvariantCulture);
                txtDuration.Text = item.DurationMins.ToString();
                txtFare.Text = item.Fare.ToString("0.00", CultureInfo.InvariantCulture);
                txtFrequency.Text = item.Frequency;
                txtOperatingHours.Text = item.OperatingHours;

                OpenModal();
            }
            else if (e.CommandName == "DeleteItem")
            {
                list.Remove(item);
                Session[SessionKey] = list;
                ShowNotice("Shuttle route <strong>" + code + "</strong> removed.", "warning");
                BindAll();
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string code = txtRouteCode.Text.Trim().ToUpperInvariant();
            string origin = txtOrigin.Text.Trim();
            string destination = txtDestination.Text.Trim();
            string stops = txtStops.Text.Trim();
            string frequency = txtFrequency.Text.Trim();
            string hours = txtOperatingHours.Text.Trim();

            if (string.IsNullOrEmpty(code) || string.IsNullOrEmpty(origin) || string.IsNullOrEmpty(destination))
            {
                ShowModalError("Please fill in Route Code, Origin Point, and Destination Point.");
                return;
            }

            double distance;
            if (!double.TryParse(txtDistance.Text.Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out distance) || distance <= 0)
            {
                ShowModalError("Please enter a valid distance greater than 0 km.");
                return;
            }

            int duration;
            if (!int.TryParse(txtDuration.Text.Trim(), out duration) || duration <= 0)
            {
                ShowModalError("Please enter a valid estimated duration (in minutes).");
                return;
            }

            double fare;
            if (!double.TryParse(txtFare.Text.Trim(), NumberStyles.Any, CultureInfo.InvariantCulture, out fare) || fare < 0)
            {
                fare = 0;
            }

            if (string.IsNullOrEmpty(stops))
            {
                stops = origin + ", " + destination;
            }

            if (string.IsNullOrEmpty(frequency)) frequency = "On demand";
            if (string.IsNullOrEmpty(hours)) hours = "06:00 – 22:00";

            List<RouteItem> list = GetRoutes();
            string editCode = hfEditCode.Value;

            if (string.IsNullOrEmpty(editCode))
            {
                if (list.Any(x => x.RouteCode.Equals(code, StringComparison.OrdinalIgnoreCase)))
                {
                    ShowModalError("Route Code '" + code + "' already exists. Please use a different code.");
                    return;
                }

                list.Add(new RouteItem
                {
                    RouteCode = code,
                    Origin = origin,
                    Destination = destination,
                    Category = ddlCategory.SelectedValue,
                    Stops = stops,
                    DistanceKm = distance,
                    DurationMins = duration,
                    Frequency = frequency,
                    OperatingHours = hours,
                    Fare = fare,
                    Status = ddlStatus.SelectedValue
                });
                ShowNotice("New shuttle route <strong>" + code + "</strong> added.", "success");
            }
            else
            {
                RouteItem existing = list.FirstOrDefault(x => x.RouteCode == editCode);
                if (existing != null)
                {
                    existing.Origin = origin;
                    existing.Destination = destination;
                    existing.Category = ddlCategory.SelectedValue;
                    existing.Stops = stops;
                    existing.DistanceKm = distance;
                    existing.DurationMins = duration;
                    existing.Frequency = frequency;
                    existing.OperatingHours = hours;
                    existing.Fare = fare;
                    existing.Status = ddlStatus.SelectedValue;
                    ShowNotice("Shuttle route <strong>" + editCode + "</strong> updated.", "success");
                }
            }

            Session[SessionKey] = list;
            BindAll();
        }

        private string GenerateNextCode(List<RouteItem> list)
        {
            int max = 0;
            foreach (RouteItem item in list)
            {
                string[] parts = item.RouteCode.Split('-');
                int num;
                if (parts.Length == 2 && int.TryParse(parts[1], out num) && num > max)
                {
                    max = num;
                }
            }
            return "R-" + (max + 1).ToString("D2");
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
            pnlNotice.CssClass = "alert rt-alert alert-" + type + " alert-dismissible fade show";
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
                            "var el = document.getElementById('routeModal'); " +
                            "if (el) { new bootstrap.Modal(el).show(); } });";
            ClientScript.RegisterStartupScript(this.GetType(), "OpenRouteModal", script, true);
        }
    }
}