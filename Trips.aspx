<%@ Page Title="Trip Schedules" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Trips.aspx.cs" Inherits="FinalAssignmentWAD.Trips" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="Styles/trips.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <!-- Breadcrumb & Tajuk Halaman -->
    <div class="d-flex flex-wrap justify-content-between align-items-start gap-3 mb-4">
        <div>
            <div class="tdms-breadcrumb">
                <a href="Trips.aspx">TDMS</a> &rsaquo; Trip Schedules
            </div>
            <h1 class="tdms-page-title">Trip Schedule Management</h1>
            <p class="tdms-page-subtitle">
                Plan daily departure timetables, boarding bays, seat allocations, and live trip statuses.
            </p>
        </div>

        <asp:LinkButton ID="btnOpenNew" runat="server" CssClass="btn btn-tdms-primary d-inline-flex align-items-center gap-2" OnClick="btnOpenNew_Click">
            <i class="bi bi-plus-lg"></i>
            <span>New Trip</span>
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
                <div class="tr-kpi-head">
                    <div class="kpi-label">Total Trips</div>
                    <span class="tr-kpi-icon tr-icon-blue"><i class="bi bi-calendar3"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblTotalTrips" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">All scheduled timetable entries</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="tr-kpi-head">
                    <div class="kpi-label">Scheduled</div>
                    <span class="tr-kpi-icon tr-icon-teal"><i class="bi bi-clock"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblScheduledCount" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Upcoming planned departures</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="tr-kpi-head">
                    <div class="kpi-label">On Time / In Transit</div>
                    <span class="tr-kpi-icon tr-icon-green"><i class="bi bi-bus-front"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblActiveCount" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Currently running or on track</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="tr-kpi-head">
                    <div class="kpi-label">Delayed / Cancelled</div>
                    <span class="tr-kpi-icon tr-icon-red"><i class="bi bi-exclamation-circle"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblDisruptedCount" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Requires dispatcher attention</div>
            </div>
        </div>
    </div>

    <!-- Panel Utama: Bar Tapis & Jadual -->
    <div class="tdms-panel">

        <!-- Bar Carian & Tapisan -->
        <div class="tdms-filter-bar">
            <div class="row g-2 align-items-center">
                <div class="col-12 col-md-4 col-lg-3">
                    <div class="input-group">
                        <span class="input-group-text bg-white"><i class="bi bi-search text-muted"></i></span>
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control border-start-0"
                            placeholder="Search trip, route, bay, driver..."></asp:TextBox>
                    </div>
                </div>

                <div class="col-6 col-md-3 col-lg-2">
                    <asp:TextBox ID="txtFilterDate" runat="server" TextMode="Date" CssClass="form-control" ToolTip="Filter by trip date"></asp:TextBox>
                </div>

                <div class="col-6 col-md-2 col-lg-2">
                    <asp:DropDownList ID="ddlFilterRoute" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Routes" Value="" />
                        <asp:ListItem Text="R-01 (KL Sentral)" Value="R-01" />
                        <asp:ListItem Text="R-02 (KLIA T1)" Value="R-02" />
                        <asp:ListItem Text="R-03 (City Centre)" Value="R-03" />
                        <asp:ListItem Text="R-04 (Golf Club)" Value="R-04" />
                        <asp:ListItem Text="R-05 (Putrajaya)" Value="R-05" />
                    </asp:DropDownList>
                </div>

                <div class="col-6 col-md-3 col-lg-2">
                    <asp:DropDownList ID="ddlFilterStatus" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Statuses" Value="" />
                        <asp:ListItem Text="Scheduled" Value="Scheduled" />
                        <asp:ListItem Text="On Time" Value="On Time" />
                        <asp:ListItem Text="In Transit" Value="In Transit" />
                        <asp:ListItem Text="Delayed" Value="Delayed" />
                        <asp:ListItem Text="Completed" Value="Completed" />
                        <asp:ListItem Text="Cancelled" Value="Cancelled" />
                    </asp:DropDownList>
                </div>

                <div class="col-6 col-md-12 col-lg-3 d-flex justify-content-end gap-2">
                    <asp:Button ID="btnFilter" runat="server" Text="Apply" CssClass="btn btn-tdms-primary px-3" OnClick="btnFilter_Click" />
                    <asp:LinkButton ID="btnReset" runat="server" CssClass="btn btn-outline-secondary d-inline-flex align-items-center gap-1" OnClick="btnReset_Click" ToolTip="Reset filters">
                        <i class="bi bi-arrow-counterclockwise"></i>
                        <span class="d-none d-sm-inline">Reset</span>
                    </asp:LinkButton>
                </div>
            </div>
        </div>

        <!-- Jadual Perjalanan (Trips) -->
        <div class="table-responsive">
            <table class="table tdms-table align-middle">
                <thead>
                    <tr>
                        <th>Trip</th>
                        <th>Route</th>
                        <th>Date &amp; Time</th>
                        <th>Assigned Fleet</th>
                        <th>Seats Booked</th>
                        <th>Status</th>
                        <th class="text-end">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptTrips" runat="server" OnItemCommand="rptTrips_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td>
                                    <div><span class="tr-code-badge"><%# Eval("TripCode") %></span></div>
                                    <div><span class="tr-bay-pill"><i class="bi bi-geo me-1"></i><%# Eval("DepartureBay") %></span></div>
                                </td>
                                <td>
                                    <div class="cell-primary">
                                        <span class="tr-route-code"><%# Eval("RouteCode") %></span>
                                        <%# Eval("RouteName") %>
                                    </div>
                                    <div class="cell-secondary"><%# Eval("RemarksDisplay") %></div>
                                </td>
                                <td>
                                    <div class="tr-time-main"><i class="bi bi-clock me-1 text-primary"></i><%# Eval("TimeRangeDisplay") %></div>
                                    <div class="cell-secondary"><i class="bi bi-calendar3 me-1"></i><%# Eval("TripDateDisplay") %></div>
                                </td>
                                <td>
                                    <div class="cell-primary"><%# Eval("VehicleDisplay") %></div>
                                    <div class="cell-secondary"><%# Eval("DriverDisplay") %></div>
                                </td>
                                <td>
                                    <div class="tr-cap-wrap">
                                        <div class="tr-cap-text"><%# Eval("SeatSummary") %></div>
                                        <div class="tr-cap-bar">
                                            <asp:Panel ID="pnlOccFill" runat="server" CssClass="tr-cap-fill"
                                                Width='<%# System.Web.UI.WebControls.Unit.Percentage(Convert.ToDouble(Eval("OccupancyPercent"))) %>'></asp:Panel>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <span class='status-badge <%# Eval("StatusCss") %>'><%# Eval("Status") %></span>
                                </td>
                                <td class="text-end text-nowrap">
                                    <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn-action"
                                        CommandName="EditItem" CommandArgument='<%# Eval("TripCode") %>' ToolTip="Edit trip">
                                        <i class="bi bi-pencil-square"></i>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn-action btn-action-delete"
                                        CommandName="DeleteItem" CommandArgument='<%# Eval("TripCode") %>'
                                        OnClientClick="return confirm('Remove this trip schedule?');" ToolTip="Delete trip">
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
        <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="tr-empty">
            <i class="bi bi-calendar-x"></i>
            <div class="fw-semibold text-dark">No matching trip schedules found</div>
            <div class="small">Try adjusting your search keywords, date, or reset the filters.</div>
        </asp:Panel>

        <!-- Footer Jadual -->
        <div class="tr-table-footer">
            <asp:Label ID="lblRowCount" runat="server"></asp:Label>
            <span><i class="bi bi-info-circle me-1"></i>Demo mode (Session data) &mdash; SQL Server connection in Step 3</span>
        </div>
    </div>

    <!-- Modal Tambah / Edit Trip -->
    <div class="modal fade" id="tripModal" tabindex="-1" aria-labelledby="tripModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header modal-header-navy">
                    <h5 class="modal-title fw-semibold" id="tripModalLabel">
                        <i class="bi bi-calendar3 me-2"></i>
                        <asp:Literal ID="litModalTitle" runat="server" Text="Schedule New Trip"></asp:Literal>
                    </h5>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>

                <div class="modal-body p-4">
                    <asp:HiddenField ID="hfEditCode" runat="server" />

                    <asp:Panel ID="pnlModalError" runat="server" Visible="false" CssClass="alert alert-danger py-2 px-3 small mb-3">
                        <asp:Label ID="lblModalError" runat="server"></asp:Label>
                    </asp:Panel>

                    <div class="row g-3">
                        <div class="col-md-4">
                            <label class="tr-modal-label">Trip Code</label>
                            <asp:TextBox ID="txtTripCode" runat="server" CssClass="form-control" placeholder="e.g. TRP-107" MaxLength="15"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="tr-modal-label">Departure Bay</label>
                            <asp:TextBox ID="txtDepartureBay" runat="server" CssClass="form-control" placeholder="e.g. Bay A1"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="tr-modal-label">Trip Status</label>
                            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Scheduled" Value="Scheduled" />
                                <asp:ListItem Text="On Time" Value="On Time" />
                                <asp:ListItem Text="In Transit" Value="In Transit" />
                                <asp:ListItem Text="Delayed" Value="Delayed" />
                                <asp:ListItem Text="Completed" Value="Completed" />
                                <asp:ListItem Text="Cancelled" Value="Cancelled" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-12">
                            <label class="tr-modal-label">Shuttle Route</label>
                            <asp:DropDownList ID="ddlRoute" runat="server" CssClass="form-select">
                                <asp:ListItem Text="R-01: Main Lobby &rarr; KL Sentral" Value="R-01|Main Lobby → KL Sentral" />
                                <asp:ListItem Text="R-02: Convention Hall &rarr; KLIA Terminal 1" Value="R-02|Convention Hall → KLIA Terminal 1" />
                                <asp:ListItem Text="R-03: Resort Wing &rarr; City Centre" Value="R-03|Resort Wing → City Centre" />
                                <asp:ListItem Text="R-04: Main Lobby &rarr; Golf Club" Value="R-04|Main Lobby → Golf Club" />
                                <asp:ListItem Text="R-05: Convention Hall &rarr; Putrajaya Sentral" Value="R-05|Convention Hall → Putrajaya Sentral" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-4">
                            <label class="tr-modal-label">Trip Date</label>
                            <asp:TextBox ID="txtTripDate" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="tr-modal-label">Departure Time</label>
                            <asp:TextBox ID="txtDepartureTime" runat="server" TextMode="Time" CssClass="form-control"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="tr-modal-label">Est. Arrival Time</label>
                            <asp:TextBox ID="txtArrivalTime" runat="server" TextMode="Time" CssClass="form-control"></asp:TextBox>
                        </div>

                        <div class="col-md-5">
                            <label class="tr-modal-label">Vehicle</label>
                            <asp:DropDownList ID="ddlVehicle" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Unassigned (Pending Fleet)" Value="Unassigned|-|0" />
                                <asp:ListItem Text="Toyota HiAce 14-Seater (WC 8821 K)" Value="Toyota HiAce 14-Seater|WC 8821 K|14" />
                                <asp:ListItem Text="Scania Touring 40-Seater (VDT 4019)" Value="Scania Touring 40-Seater|VDT 4019|40" />
                                <asp:ListItem Text="Hino RM2 32-Seater (WQP 7732)" Value="Hino RM2 32-Seater|WQP 7732|32" />
                                <asp:ListItem Text="Toyota Vellfire 7-Seater (VHG 5510)" Value="Toyota Vellfire 7-Seater|VHG 5510|7" />
                                <asp:ListItem Text="Nissan Urvan NV350 (BPL 2198)" Value="Nissan Urvan NV350|BPL 2198|14" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-4">
                            <label class="tr-modal-label">Assigned Driver</label>
                            <asp:DropDownList ID="ddlDriver" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Unassigned" Value="Unassigned" />
                                <asp:ListItem Text="Syahmi Hakim" Value="Syahmi Hakim" />
                                <asp:ListItem Text="Hafiz Roslan" Value="Hafiz Roslan" />
                                <asp:ListItem Text="Rizal Ahmad" Value="Rizal Ahmad" />
                                <asp:ListItem Text="Zulhilmi Nasir" Value="Zulhilmi Nasir" />
                                <asp:ListItem Text="Farid Iskandar" Value="Farid Iskandar" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-3">
                            <label class="tr-modal-label">Booked Seats</label>
                            <asp:TextBox ID="txtBookedSeats" runat="server" TextMode="Number" min="0" CssClass="form-control" placeholder="0"></asp:TextBox>
                        </div>

                        <div class="col-12">
                            <label class="tr-modal-label">Schedule Remarks (Optional)</label>
                            <asp:TextBox ID="txtRemarks" runat="server" TextMode="MultiLine" Rows="2" CssClass="form-control"
                                placeholder="e.g. Conference morning dispatch or express non-stop service"></asp:TextBox>
                        </div>
                    </div>
                </div>

                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnSave" runat="server" Text="Save Trip" CssClass="btn btn-tdms-primary" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>
    </div>

</asp:Content>