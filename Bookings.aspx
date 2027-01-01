<%@ Page Title="Passenger Bookings" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Bookings.aspx.cs" Inherits="FinalAssignmentWAD.Bookings" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="Styles/bookings.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <!-- Breadcrumb & Tajuk Halaman -->
    <div class="d-flex flex-wrap justify-content-between align-items-start gap-3 mb-4">
        <div>
            <div class="tdms-breadcrumb">
                <a href="Bookings.aspx">TDMS</a> &rsaquo; Passenger Bookings
            </div>
            <h1 class="tdms-page-title">Passenger Booking Management</h1>
            <p class="tdms-page-subtitle">
                Manage shuttle seat reservations, pickup points, boarding statuses, and passenger requests.
            </p>
        </div>

        <asp:LinkButton ID="btnOpenNew" runat="server" CssClass="btn btn-tdms-primary d-inline-flex align-items-center gap-2" OnClick="btnOpenNew_Click">
            <i class="bi bi-plus-lg"></i>
            <span>New Booking</span>
        </asp:LinkButton>
    </div>

    <!-- Banner Notis -->
    <asp:Panel ID="pnlNotice" runat="server" Visible="false" role="alert">
        <asp:Label ID="lblNotice" runat="server"></asp:Label>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </asp:Panel>

    <!-- Kad KPI -->
    <div class="row g-3 mb-4">
        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="bk-kpi-head">
                    <div class="kpi-label">Total Bookings</div>
                    <span class="bk-kpi-icon bk-icon-blue"><i class="bi bi-ticket-perforated"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblTotalBookings" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">All recorded reservations</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="bk-kpi-head">
                    <div class="kpi-label">Confirmed / Boarded</div>
                    <span class="bk-kpi-icon bk-icon-green"><i class="bi bi-check-circle"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblConfirmedCount" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Verified seat allocations</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="bk-kpi-head">
                    <div class="kpi-label">Pending Approval</div>
                    <span class="bk-kpi-icon bk-icon-amber"><i class="bi bi-hourglass-split"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblPendingCount" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Awaiting coordinator check</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="bk-kpi-head">
                    <div class="kpi-label">Reserved Seats</div>
                    <span class="bk-kpi-icon bk-icon-teal"><i class="bi bi-people"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblReservedSeats" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Active seats (excl. cancelled)</div>
            </div>
        </div>
    </div>

    <!-- Panel Utama: Bar Tapis & Jadual -->
    <div class="tdms-panel">

        <!-- Bar Carian & Tapisan -->
        <div class="tdms-filter-bar">
            <div class="row g-2 align-items-center">
                <div class="col-12 col-md-4 col-lg-4">
                    <div class="input-group">
                        <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control border-start-0"
                            placeholder="Search booking ID, passenger, email, or pickup..."></asp:TextBox>
                    </div>
                </div>

                <div class="col-6 col-md-3 col-lg-3">
                    <asp:DropDownList ID="ddlFilterTrip" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Trips" Value="" />
                        <asp:ListItem Text="TRP-101 (R-01 KL Sentral)" Value="TRP-101" />
                        <asp:ListItem Text="TRP-102 (R-02 KLIA T1)" Value="TRP-102" />
                        <asp:ListItem Text="TRP-103 (R-03 City Centre)" Value="TRP-103" />
                        <asp:ListItem Text="TRP-104 (R-04 Golf Club)" Value="TRP-104" />
                        <asp:ListItem Text="TRP-105 (R-01 KL Sentral)" Value="TRP-105" />
                        <asp:ListItem Text="TRP-106 (R-02 KLIA T1)" Value="TRP-106" />
                    </asp:DropDownList>
                </div>

                <div class="col-6 col-md-3 col-lg-2">
                    <asp:DropDownList ID="ddlFilterStatus" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Statuses" Value="" />
                        <asp:ListItem Text="Confirmed" Value="Confirmed" />
                        <asp:ListItem Text="Pending" Value="Pending" />
                        <asp:ListItem Text="Boarded" Value="Boarded" />
                        <asp:ListItem Text="Completed" Value="Completed" />
                        <asp:ListItem Text="Cancelled" Value="Cancelled" />
                    </asp:DropDownList>
                </div>

                <div class="col-12 col-md-2 col-lg-3 d-flex justify-content-md-end gap-2">
                    <asp:Button ID="btnFilter" runat="server" Text="Apply" CssClass="btn btn-tdms-primary px-3" OnClick="btnFilter_Click" />
                    <asp:LinkButton ID="btnReset" runat="server" CssClass="btn btn-outline-secondary d-inline-flex align-items-center gap-1" OnClick="btnReset_Click" ToolTip="Reset filters">
                        <i class="bi bi-arrow-counterclockwise"></i>
                        <span class="d-md-none d-lg-inline">Reset</span>
                    </asp:LinkButton>
                </div>
            </div>
        </div>

        <!-- Jadual Tempahan Penumpang -->
        <div class="table-responsive">
            <table class="table tdms-table align-middle">
                <thead>
                    <tr>
                        <th>Booking ID</th>
                        <th>Passenger</th>
                        <th>Trip &amp; Route</th>
                        <th>Pickup Point</th>
                        <th>Seats &amp; Fare</th>
                        <th>Status</th>
                        <th class="text-end">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptBookings" runat="server" OnItemCommand="rptBookings_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td>
                                    <div><span class="bk-code-badge"><%# Eval("BookingId") %></span></div>
                                    <div class="cell-secondary"><i class="bi bi-clock-history me-1"></i>Booked <%# Eval("BookedDateDisplay") %></div>
                                </td>
                                <td>
                                    <div class="bk-pax-wrap">
                                        <span class="bk-avatar"><%# Eval("PassengerInitials") %></span>
                                        <div>
                                            <div class="cell-primary">
                                                <%# Eval("PassengerName") %>
                                                <span class="bk-type-pill"><%# Eval("PassengerType") %></span>
                                            </div>
                                            <div class="cell-secondary">
                                                <i class="bi bi-envelope me-1"></i><%# Eval("PassengerEmail") %>
                                                &bull; <%# Eval("PassengerPhone") %>
                                            </div>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div class="cell-primary">
                                        <span class="bk-route-code"><%# Eval("TripCode") %></span>
                                        <%# Eval("RouteName") %>
                                    </div>
                                    <div class="cell-secondary">
                                        <i class="bi bi-calendar3 me-1"></i><%# Eval("TripDateDisplay") %>
                                        &bull; <i class="bi bi-clock ms-1 me-1"></i><%# Eval("TripTime") %>
                                    </div>
                                </td>
                                <td>
                                    <div class="cell-primary"><i class="bi bi-geo-alt me-1 text-primary"></i><%# Eval("PickupStop") %></div>
                                    <div class="cell-secondary"><%# Eval("RequestDisplay") %></div>
                                </td>
                                <td>
                                    <div class="mb-1">
                                        <span class="bk-seats-pill"><i class="bi bi-person me-1"></i><%# Eval("SeatsDisplay") %></span>
                                    </div>
                                    <span class='<%# Eval("FareCss") %>'><%# Eval("TotalFareDisplay") %></span>
                                </td>
                                <td>
                                    <span class='status-badge <%# Eval("StatusCss") %>'><%# Eval("Status") %></span>
                                </td>
                                <td class="text-end text-nowrap">
                                    <asp:LinkButton ID="btnConfirm" runat="server" CssClass="btn-action btn-action-confirm"
                                        CommandName="ConfirmItem" CommandArgument='<%# Eval("BookingId") %>'
                                        Visible='<%# Convert.ToString(Eval("Status")) == "Pending" %>'
                                        ToolTip="Confirm booking">
                                        <i class="bi bi-check-lg"></i>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn-action"
                                        CommandName="EditItem" CommandArgument='<%# Eval("BookingId") %>' ToolTip="Edit booking">
                                        <i class="bi bi-pencil-square"></i>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn-action btn-action-delete"
                                        CommandName="DeleteItem" CommandArgument='<%# Eval("BookingId") %>'
                                        OnClientClick="return confirm('Remove this passenger booking?');" ToolTip="Delete booking">
                                        <i class="bi bi-trash"></i>
                                    </asp:LinkButton>
                                </td>
                            </tr>
                        </ItemTemplate>
                    </asp:Repeater>
                </tbody>
            </table>
        </div>

        <!-- Paparan Jika Tiada Data -->
        <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="bk-empty">
            <i class="bi bi-ticket"></i>
            <div class="fw-semibold text-dark">No matching passenger bookings found</div>
            <div class="small">Try adjusting your search keywords or reset the filters.</div>
        </asp:Panel>

        <!-- Footer Jadual -->
        <div class="bk-table-footer">
            <asp:Label ID="lblRowCount" runat="server"></asp:Label>
            <span><i class="bi bi-info-circle me-1"></i>Demo mode (Session data) &mdash; SQL Server connection in Step 3</span>
        </div>
    </div>

    <!-- Modal Tambah / Edit Tempahan -->
    <div class="modal fade" id="bookingModal" tabindex="-1" aria-labelledby="bookingModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header modal-header-navy">
                    <h5 class="modal-title fw-semibold" id="bookingModalLabel">
                        <i class="bi bi-ticket-perforated me-2"></i>
                        <asp:Literal ID="litModalTitle" runat="server" Text="Create Passenger Booking"></asp:Literal>
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body p-4">
                    <asp:HiddenField ID="hfEditId" runat="server" />

                    <asp:Panel ID="pnlModalError" runat="server" Visible="false" CssClass="alert alert-danger py-2 px-3 small mb-3">
                        <asp:Label ID="lblModalError" runat="server"></asp:Label>
                    </asp:Panel>

                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="bk-modal-label">Passenger Full Name</label>
                            <asp:TextBox ID="txtPassengerName" runat="server" CssClass="form-control" placeholder="e.g. Azlan Salleh"></asp:TextBox>
                        </div>

                        <div class="col-md-6">
                            <label class="bk-modal-label">Passenger Type</label>
                            <asp:DropDownList ID="ddlPassengerType" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Hotel Guest" Value="Hotel Guest" />
                                <asp:ListItem Text="Conference Delegate" Value="Conference Delegate" />
                                <asp:ListItem Text="VIP Guest" Value="VIP Guest" />
                                <asp:ListItem Text="Staff" Value="Staff" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-6">
                            <label class="bk-modal-label">Email Address</label>
                            <asp:TextBox ID="txtPassengerEmail" runat="server" TextMode="Email" CssClass="form-control" placeholder="e.g. azlan.salleh@email.com"></asp:TextBox>
                        </div>

                        <div class="col-md-6">
                            <label class="bk-modal-label">Phone Number</label>
                            <asp:TextBox ID="txtPassengerPhone" runat="server" CssClass="form-control" placeholder="e.g. 012-345 6789"></asp:TextBox>
                        </div>

                        <div class="col-12">
                            <label class="bk-modal-label">Select Trip Schedule</label>
                            <asp:DropDownList ID="ddlTrip" runat="server" CssClass="form-select">
                                <asp:ListItem Text="TRP-101 | R-01 Main Lobby &rarr; KL Sentral (02 Jan, 08:30 &bull; Complimentary)" Value="TRP-101|R-01|Main Lobby → KL Sentral|2027-01-02|08:30|0" />
                                <asp:ListItem Text="TRP-102 | R-02 Convention Hall &rarr; KLIA Terminal 1 (02 Jan, 10:00 &bull; RM 25/seat)" Value="TRP-102|R-02|Convention Hall → KLIA Terminal 1|2027-01-02|10:00|25" />
                                <asp:ListItem Text="TRP-103 | R-03 Resort Wing &rarr; City Centre (02 Jan, 14:15 &bull; Complimentary)" Value="TRP-103|R-03|Resort Wing → City Centre|2027-01-02|14:15|0" />
                                <asp:ListItem Text="TRP-104 | R-04 Main Lobby &rarr; Golf Club (03 Jan, 09:00 &bull; Complimentary)" Value="TRP-104|R-04|Main Lobby → Golf Club|2027-01-03|09:00|0" />
                                <asp:ListItem Text="TRP-105 | R-01 Main Lobby &rarr; KL Sentral (03 Jan, 16:30 &bull; Complimentary)" Value="TRP-105|R-01|Main Lobby → KL Sentral|2027-01-03|16:30|0" />
                                <asp:ListItem Text="TRP-106 | R-02 Convention Hall &rarr; KLIA Terminal 1 (02 Jan, 07:00 &bull; RM 25/seat)" Value="TRP-106|R-02|Convention Hall → KLIA Terminal 1|2027-01-02|07:00|25" />
                            </asp:DropDownList>
                            <div class="bk-hint">Total fare is calculated automatically based on selected trip and seats.</div>
                        </div>

                        <div class="col-md-5">
                            <label class="bk-modal-label">Pickup Stop</label>
                            <asp:TextBox ID="txtPickupStop" runat="server" CssClass="form-control" placeholder="e.g. Main Lobby"></asp:TextBox>
                        </div>

                        <div class="col-md-3">
                            <label class="bk-modal-label">No. of Seats</label>
                            <asp:TextBox ID="txtSeatCount" runat="server" TextMode="Number" min="1" max="10" CssClass="form-control" placeholder="1"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="bk-modal-label">Booking Status</label>
                            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Pending" Value="Pending" />
                                <asp:ListItem Text="Confirmed" Value="Confirmed" />
                                <asp:ListItem Text="Boarded" Value="Boarded" />
                                <asp:ListItem Text="Completed" Value="Completed" />
                                <asp:ListItem Text="Cancelled" Value="Cancelled" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-12">
                            <label class="bk-modal-label">Special Request / Luggage Note (Optional)</label>
                            <asp:TextBox ID="txtSpecialRequest" runat="server" TextMode="MultiLine" Rows="2" CssClass="form-control"
                                placeholder="e.g. 2 large suitcases, wheelchair assistance"></asp:TextBox>
                        </div>
                    </div>
                </div>

                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnSave" runat="server" Text="Save Booking" CssClass="btn btn-tdms-primary" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>
    </div>

</asp:Content>