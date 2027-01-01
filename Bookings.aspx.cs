using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace FinalAssignmentWAD
{
    public partial class Bookings : Page
    {
        private const string SessionKey = "TDMS_PassengerBookings_Demo";

        [Serializable]
        private class BookingItem
        {
            public string BookingId { get; set; }
            public string BookedDate { get; set; }
            public string PassengerName { get; set; }
            public string PassengerEmail { get; set; }
            public string PassengerPhone { get; set; }
            public string PassengerType { get; set; }
            public string TripCode { get; set; }
            public string RouteCode { get; set; }
            public string RouteName { get; set; }
            public string TripDate { get; set; }
            public string TripTime { get; set; }
            public string PickupStop { get; set; }
            public int SeatCount { get; set; }
            public double FarePerSeat { get; set; }
            public string Status { get; set; }
            public string SpecialRequest { get; set; }

            public string PassengerInitials
            {
                get
                {
                    if (string.IsNullOrWhiteSpace(PassengerName)) return "PX";
                    string[] parts = PassengerName.Trim().Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries);
                    if (parts.Length == 1) return parts[0].Substring(0, Math.Min(2, parts[0].Length)).ToUpper();
                    return (parts[0][0].ToString() + parts[1][0].ToString()).ToUpper();
                }
            }

            public string BookedDateDisplay
            {
                get { return FormatShortDate(BookedDate); }
            }

            public string TripDateDisplay
            {
                get { return FormatShortDate(TripDate); }
            }

            public string SeatsDisplay
            {
                get { return SeatCount + (SeatCount == 1 ? " seat" : " seats"); }
            }

            public double TotalFare
            {
                get { return FarePerSeat * SeatCount; }
            }

            public string TotalFareDisplay
            {
                get
                {
                    if (TotalFare <= 0) return "Complimentary";
                    return "RM " + TotalFare.ToString("0.00", CultureInfo.InvariantCulture);
                }
            }

            public string FareCss
            {
                get { return TotalFare <= 0 ? "bk-fare-free" : "bk-fare-paid"; }
            }

            public string RequestDisplay
            {
                get { return string.IsNullOrWhiteSpace(SpecialRequest) ? "No special request" : SpecialRequest; }
            }

            public string StatusCss
            {
                get
                {
                    switch (Status)
                    {
                        case "Confirmed": return "status-confirmed";
                        case "Boarded": return "status-transit";
                        case "Pending": return "status-pending";
                        case "Completed": return "status-completed";
                        case "Cancelled": return "status-cancelled";
                        default: return "status-pending";
                    }
                }
            }

            private static string FormatShortDate(string isoDate)
            {
                DateTime dt;
                if (DateTime.TryParseExact(isoDate, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out dt))
                {
                    return dt.ToString("dd MMM yyyy", CultureInfo.InvariantCulture);
                }
                return isoDate;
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
        private List<BookingItem> GetBookings()
        {
            var list = Session[SessionKey] as List<BookingItem>;
            if (list == null)
            {
                list = new List<BookingItem>
                {
                    new BookingItem
                    {
                        BookingId = "BK-2027-001",
                        BookedDate = "2027-01-01",
                        PassengerName = "Azlan Salleh",
                        PassengerEmail = "azlan.salleh@email.com",
                        PassengerPhone = "012-345 6789",
                        PassengerType = "Conference Delegate",
                        TripCode = "TRP-101",
                        RouteCode = "R-01",
                        RouteName = "Main Lobby → KL Sentral",
                        TripDate = "2027-01-02",
                        TripTime = "08:30",
                        PickupStop = "Main Lobby",
                        SeatCount = 1,
                        FarePerSeat = 0.00,
                        Status = "Boarded",
                        SpecialRequest = "Window seat preferred"
                    },
                    new BookingItem
                    {
                        BookingId = "BK-2027-002",
                        BookedDate = "2027-01-01",
                        PassengerName = "Nurul Huda Ismail",
                        PassengerEmail = "nurul.huda@globaltech.my",
                        PassengerPhone = "019-778 2310",
                        PassengerType = "Conference Delegate",
                        TripCode = "TRP-102",
                        RouteCode = "R-02",
                        RouteName = "Convention Hall → KLIA Terminal 1",
                        TripDate = "2027-01-02",
                        TripTime = "10:00",
                        PickupStop = "Convention Hall",
                        SeatCount = 2,
                        FarePerSeat = 25.00,
                        Status = "Confirmed",
                        SpecialRequest = "3 checked suitcases"
                    },
                    new BookingItem
                    {
                        BookingId = "BK-2027-003",
                        BookedDate = "2027-01-02",
                        PassengerName = "Daniel Tan Wei Ming",
                        PassengerEmail = "daniel.tan@email.com",
                        PassengerPhone = "016-221 9045",
                        PassengerType = "Hotel Guest",
                        TripCode = "TRP-103",
                        RouteCode = "R-03",
                        RouteName = "Resort Wing → City Centre",
                        TripDate = "2027-01-02",
                        TripTime = "14:15",
                        PickupStop = "Resort Wing",
                        SeatCount = 3,
                        FarePerSeat = 0.00,
                        Status = "Pending",
                        SpecialRequest = "Travelling with stroller"
                    },
                    new BookingItem
                    {
                        BookingId = "BK-2027-004",
                        BookedDate = "2027-01-02",
                        PassengerName = "Kavitha Subramaniam",
                        PassengerEmail = "kavitha.s@seriharmoni.com",
                        PassengerPhone = "017-554 1189",
                        PassengerType = "VIP Guest",
                        TripCode = "TRP-104",
                        RouteCode = "R-04",
                        RouteName = "Main Lobby → Golf Club",
                        TripDate = "2027-01-03",
                        TripTime = "09:00",
                        PickupStop = "Main Lobby",
                        SeatCount = 2,
                        FarePerSeat = 0.00,
                        Status = "Pending",
                        SpecialRequest = "2 golf bags"
                    },
                    new BookingItem
                    {
                        BookingId = "BK-2027-005",
                        BookedDate = "2027-01-01",
                        PassengerName = "Harith Zainal",
                        PassengerEmail = "harith.z@email.com",
                        PassengerPhone = "013-902 4412",
                        PassengerType = "Hotel Guest",
                        TripCode = "TRP-106",
                        RouteCode = "R-02",
                        RouteName = "Convention Hall → KLIA Terminal 1",
                        TripDate = "2027-01-02",
                        TripTime = "07:00",
                        PickupStop = "VIP Porte-Cochère",
                        SeatCount = 1,
                        FarePerSeat = 25.00,
                        Status = "Completed",
                        SpecialRequest = string.Empty
                    },
                    new BookingItem
                    {
                        BookingId = "BK-2027-006",
                        BookedDate = "2027-01-02",
                        PassengerName = "Siti Aishah Rahman",
                        PassengerEmail = "aishah.r@email.com",
                        PassengerPhone = "011-230 8876",
                        PassengerType = "Staff",
                        TripCode = "TRP-105",
                        RouteCode = "R-01",
                        RouteName = "Main Lobby → KL Sentral",
                        TripDate = "2027-01-03",
                        TripTime = "16:30",
                        PickupStop = "East Wing Drop-Off",
                        SeatCount = 1,
                        FarePerSeat = 0.00,
                        Status = "Cancelled",
                        SpecialRequest = "Trip rescheduled due to fleet check"
                    }
                };
                Session[SessionKey] = list;
            }
            return list;
        }

        private void BindAll()
        {
            List<BookingItem> all = GetBookings();

            // Kira KPI daripada semua rekod
            lblTotalBookings.Text = all.Count.ToString();
            lblConfirmedCount.Text = all.Count(x => x.Status == "Confirmed" || x.Status == "Boarded").ToString();
            lblPendingCount.Text = all.Count(x => x.Status == "Pending").ToString();
            lblReservedSeats.Text = all.Where(x => x.Status != "Cancelled").Sum(x => x.SeatCount).ToString();

            // Tapis ikut carian, trip & status
            string keyword = txtSearch.Text.Trim().ToLowerInvariant();
            string tripFilter = ddlFilterTrip.SelectedValue;
            string statusFilter = ddlFilterStatus.SelectedValue;

            IEnumerable<BookingItem> query = all;

            if (!string.IsNullOrEmpty(keyword))
            {
                query = query.Where(x =>
                    x.BookingId.ToLowerInvariant().Contains(keyword) ||
                    x.PassengerName.ToLowerInvariant().Contains(keyword) ||
                    x.PassengerEmail.ToLowerInvariant().Contains(keyword) ||
                    x.PassengerPhone.ToLowerInvariant().Contains(keyword) ||
                    x.TripCode.ToLowerInvariant().Contains(keyword) ||
                    x.PickupStop.ToLowerInvariant().Contains(keyword) ||
                    x.RouteName.ToLowerInvariant().Contains(keyword));
            }

            if (!string.IsNullOrEmpty(tripFilter))
            {
                query = query.Where(x => x.TripCode == tripFilter);
            }

            if (!string.IsNullOrEmpty(statusFilter))
            {
                query = query.Where(x => x.Status == statusFilter);
            }

            List<BookingItem> filtered = query
                .OrderByDescending(x => x.BookingId)
                .ToList();

            rptBookings.DataSource = filtered;
            rptBookings.DataBind();

            pnlEmpty.Visible = (filtered.Count == 0);
            lblRowCount.Text = "Showing " + filtered.Count + " of " + all.Count + " passenger bookings";
        }

        protected void btnFilter_Click(object sender, EventArgs e)
        {
            pnlNotice.Visible = false;
            BindAll();
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            txtSearch.Text = string.Empty;
            ddlFilterTrip.SelectedIndex = 0;
            ddlFilterStatus.SelectedIndex = 0;
            pnlNotice.Visible = false;
            BindAll();
        }

        protected void btnOpenNew_Click(object sender, EventArgs e)
        {
            hfEditId.Value = string.Empty;
            litModalTitle.Text = "Create Passenger Booking";
            pnlModalError.Visible = false;

            txtPassengerName.Text = string.Empty;
            ddlPassengerType.SelectedIndex = 0;
            txtPassengerEmail.Text = string.Empty;
            txtPassengerPhone.Text = string.Empty;
            ddlTrip.SelectedIndex = 0;
            txtPickupStop.Text = "Main Lobby";
            txtSeatCount.Text = "1";
            ddlStatus.SelectedValue = "Pending";
            txtSpecialRequest.Text = string.Empty;

            OpenModal();
        }

        protected void rptBookings_ItemCommand(object source, RepeaterCommandEventArgs e)
        {
            string id = Convert.ToString(e.CommandArgument);
            List<BookingItem> list = GetBookings();
            BookingItem item = list.FirstOrDefault(x => x.BookingId == id);
            if (item == null) return;

            if (e.CommandName == "ConfirmItem")
            {
                item.Status = "Confirmed";
                Session[SessionKey] = list;
                ShowNotice("Booking <strong>" + Server.HtmlEncode(id) + "</strong> for " + Server.HtmlEncode(item.PassengerName) + " confirmed.", "success");
                BindAll();
            }
            else if (e.CommandName == "EditItem")
            {
                hfEditId.Value = item.BookingId;
                litModalTitle.Text = "Edit Booking (" + item.BookingId + ")";
                pnlModalError.Visible = false;

                txtPassengerName.Text = item.PassengerName;
                SafeSelect(ddlPassengerType, item.PassengerType);
                txtPassengerEmail.Text = item.PassengerEmail;
                txtPassengerPhone.Text = item.PassengerPhone;

                string fareToken = item.FarePerSeat.ToString("0", CultureInfo.InvariantCulture);
                SafeSelect(ddlTrip, item.TripCode + "|" + item.RouteCode + "|" + item.RouteName + "|" + item.TripDate + "|" + item.TripTime + "|" + fareToken);

                txtPickupStop.Text = item.PickupStop;
                txtSeatCount.Text = item.SeatCount.ToString();
                SafeSelect(ddlStatus, item.Status);
                txtSpecialRequest.Text = item.SpecialRequest;

                OpenModal();
            }
            else if (e.CommandName == "DeleteItem")
            {
                list.Remove(item);
                Session[SessionKey] = list;
                ShowNotice("Booking <strong>" + Server.HtmlEncode(id) + "</strong> removed.", "warning");
                BindAll();
            }
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            string name = txtPassengerName.Text.Trim();
            string email = txtPassengerEmail.Text.Trim();
            string phone = txtPassengerPhone.Text.Trim();
            string pickup = txtPickupStop.Text.Trim();

            if (string.IsNullOrEmpty(name) || string.IsNullOrEmpty(email))
            {
                ShowModalError("Please enter Passenger Full Name and Email Address.");
                return;
            }

            if (string.IsNullOrEmpty(phone)) phone = "-";
            if (string.IsNullOrEmpty(pickup)) pickup = "Main Lobby";

            int seats;
            if (!int.TryParse(txtSeatCount.Text.Trim(), out seats) || seats < 1 || seats > 10)
            {
                ShowModalError("Number of seats must be between 1 and 10 per booking.");
                return;
            }

            string[] tParts = ddlTrip.SelectedValue.Split('|');
            double farePerSeat;
            if (!double.TryParse(tParts[5], NumberStyles.Any, CultureInfo.InvariantCulture, out farePerSeat))
            {
                farePerSeat = 0;
            }

            List<BookingItem> list = GetBookings();
            string editId = hfEditId.Value;

            if (string.IsNullOrEmpty(editId))
            {
                string newId = GenerateNextId(list);
                list.Insert(0, new BookingItem
                {
                    BookingId = newId,
                    BookedDate = DateTime.Today.ToString("yyyy-MM-dd"),
                    PassengerName = name,
                    PassengerEmail = email,
                    PassengerPhone = phone,
                    PassengerType = ddlPassengerType.SelectedValue,
                    TripCode = tParts[0],
                    RouteCode = tParts[1],
                    RouteName = tParts[2],
                    TripDate = tParts[3],
                    TripTime = tParts[4],
                    PickupStop = pickup,
                    SeatCount = seats,
                    FarePerSeat = farePerSeat,
                    Status = ddlStatus.SelectedValue,
                    SpecialRequest = txtSpecialRequest.Text.Trim()
                });
                ShowNotice("New booking <strong>" + Server.HtmlEncode(newId) + "</strong> created for " + Server.HtmlEncode(name) + ".", "success");
            }
            else
            {
                BookingItem existing = list.FirstOrDefault(x => x.BookingId == editId);
                if (existing != null)
                {
                    existing.PassengerName = name;
                    existing.PassengerEmail = email;
                    existing.PassengerPhone = phone;
                    existing.PassengerType = ddlPassengerType.SelectedValue;
                    existing.TripCode = tParts[0];
                    existing.RouteCode = tParts[1];
                    existing.RouteName = tParts[2];
                    existing.TripDate = tParts[3];
                    existing.TripTime = tParts[4];
                    existing.PickupStop = pickup;
                    existing.SeatCount = seats;
                    existing.FarePerSeat = farePerSeat;
                    existing.Status = ddlStatus.SelectedValue;
                    existing.SpecialRequest = txtSpecialRequest.Text.Trim();
                    ShowNotice("Booking <strong>" + Server.HtmlEncode(editId) + "</strong> updated.", "success");
                }
            }

            Session[SessionKey] = list;
            BindAll();
        }

        private string GenerateNextId(List<BookingItem> list)
        {
            int max = 0;
            foreach (BookingItem item in list)
            {
                string[] parts = item.BookingId.Split('-');
                int num;
                if (parts.Length == 3 && int.TryParse(parts[2], out num) && num > max)
                {
                    max = num;
                }
            }
            return "BK-2027-" + (max + 1).ToString("D3");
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
            pnlNotice.CssClass = "alert bk-alert alert-" + type + " alert-dismissible fade show";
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
                            "var el = document.getElementById('bookingModal'); " +
                            "if (el) { new bootstrap.Modal(el).show(); } });";
            ClientScript.RegisterStartupScript(this.GetType(), "OpenBookingModal", script, true);
        }
    }
}