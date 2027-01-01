<%@ Page Title="Vehicle Assignments" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="VehicleAssignment.aspx.cs" Inherits="FinalAssignmentWAD.VehicleAssignment" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="Styles/vehicle-assignment.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <!-- Breadcrumb & Tajuk Halaman -->
    <div class="d-flex flex-wrap justify-content-between align-items-start gap-3 mb-4">
        <div>
            <div class="tdms-breadcrumb">
                <a href="VehicleAssignment.aspx">TDMS</a> &rsaquo; Vehicle Assignments
            </div>
            <h1 class="tdms-page-title">Vehicle Assignment Management</h1>
            <p class="tdms-page-subtitle">
                Assign shuttle vehicles and drivers to scheduled trips across Seri Harmoni routes.
            </p>
        </div>

        <asp:LinkButton ID="btnOpenNew" runat="server" CssClass="btn btn-tdms-primary d-inline-flex align-items-center gap-2" OnClick="btnOpenNew_Click">
            <i class="bi bi-plus-lg"></i>
            <span>New Assignment</span>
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
                <div class="va-kpi-head">
                    <div class="kpi-label">Total Assignments</div>
                    <span class="va-kpi-icon va-icon-blue"><i class="bi bi-bus-front"></i></span>
                </div>
                <div class="kpi-value">
                    <asp:Label ID="lblTotalFleet" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Active roster entries</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="va-kpi-head">
                    <div class="kpi-label">On Duty</div>
                    <span class="va-kpi-icon va-icon-green"><i class="bi bi-check-circle"></i></span>
                </div>
                <div class="kpi-value">
                    <asp:Label ID="lblActiveCount" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Currently operating trips</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="va-kpi-head">
                    <div class="kpi-label">Scheduled / Standby</div>
                    <span class="va-kpi-icon va-icon-amber"><i class="bi bi-clock"></i></span>
                </div>
                <div class="kpi-value">
                    <asp:Label ID="lblScheduledCount" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Ready for upcoming dispatch</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="va-kpi-head">
                    <div class="kpi-label">Maintenance</div>
                    <span class="va-kpi-icon va-icon-red"><i class="bi bi-tools"></i></span>
                </div>
                <div class="kpi-value">
                    <asp:Label ID="lblMaintenanceCount" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Temporarily unavailable</div>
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
                            placeholder="Search ID, plate, driver, or route..."></asp:TextBox>
                    </div>
                </div>

                <div class="col-6 col-md-3 col-lg-3">
                    <asp:DropDownList ID="ddlFilterStatus" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Statuses" Value="" />
                        <asp:ListItem Text="On Duty" Value="On Duty" />
                        <asp:ListItem Text="Scheduled" Value="Scheduled" />
                        <asp:ListItem Text="Standby" Value="Standby" />
                        <asp:ListItem Text="Completed" Value="Completed" />
                        <asp:ListItem Text="Maintenance" Value="Maintenance" />
                    </asp:DropDownList>
                </div>

                <div class="col-6 col-md-3 col-lg-2">
                    <asp:DropDownList ID="ddlFilterType" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Types" Value="" />
                        <asp:ListItem Text="Coach Bus" Value="Coach Bus" />
                        <asp:ListItem Text="Shuttle Bus" Value="Shuttle Bus" />
                        <asp:ListItem Text="Shuttle Van" Value="Shuttle Van" />
                        <asp:ListItem Text="MPV" Value="MPV" />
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

        <!-- Jadual Tugasan Kenderaan -->
        <div class="table-responsive">
            <table class="table tdms-table align-middle">
                <thead>
                    <tr>
                        <th>Assignment</th>
                        <th>Vehicle</th>
                        <th>Driver</th>
                        <th>Route &amp; Schedule</th>
                        <th>Capacity</th>
                        <th>Status</th>
                        <th class="text-end">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptAssignments" runat="server" OnItemCommand="rptAssignments_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td>
                                    <div class="cell-primary"><%# Eval("AssignmentId") %></div>
                                    <div class="cell-secondary"><%# Eval("TripCode") %></div>
                                </td>
                                <td>
                                    <div class="cell-primary"><%# Eval("VehicleName") %></div>
                                    <div>
                                        <span class="va-plate"><%# Eval("PlateNumber") %></span>
                                        <span class="va-type-pill"><%# Eval("VehicleType") %></span>
                                    </div>
                                </td>
                                <td>
                                    <div class="va-driver-wrap">
                                        <span class="va-avatar"><%# Eval("DriverInitials") %></span>
                                        <div>
                                            <div class="cell-primary"><%# Eval("DriverName") %></div>
                                            <div class="cell-secondary"><i class="bi bi-telephone me-1"></i><%# Eval("DriverPhone") %></div>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <div class="cell-primary">
                                        <span class="va-route-code"><%# Eval("RouteCode") %></span>
                                        <%# Eval("RouteName") %>
                                    </div>
                                    <div class="cell-secondary">
                                        <i class="bi bi-calendar3 me-1"></i><%# Eval("TripDateDisplay") %>
                                        &bull; <i class="bi bi-clock ms-1 me-1"></i><%# Eval("TripTime") %>
                                    </div>
                                </td>
                                <td>
                                    <div class="va-cap-wrap">
                                        <div class="va-cap-text"><%# Eval("AssignedSeats") %> / <%# Eval("TotalSeats") %> seats</div>
                                        <div class="va-cap-bar">
                                            <asp:Panel ID="pnlCapFill" runat="server" CssClass="va-cap-fill"
                                                Width='<%# System.Web.UI.WebControls.Unit.Percentage(Convert.ToDouble(Eval("CapacityPercent"))) %>'>
                                            </asp:Panel>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <span class='status-badge <%# Eval("StatusCss") %>'><%# Eval("Status") %></span>
                                </td>
                                <td class="text-end text-nowrap">
                                    <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn-action"
                                        CommandName="EditItem" CommandArgument='<%# Eval("AssignmentId") %>' ToolTip="Edit assignment">
                                        <i class="bi bi-pencil-square"></i>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn-action btn-action-delete"
                                        CommandName="DeleteItem" CommandArgument='<%# Eval("AssignmentId") %>'
                                        OnClientClick="return confirm('Remove this vehicle assignment?');" ToolTip="Delete assignment">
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
        <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="va-empty">
            <i class="bi bi-inbox"></i>
            <div class="fw-semibold text-dark">No matching assignments found</div>
            <div class="small">Try adjusting your search keywords or reset the filters.</div>
        </asp:Panel>

        <!-- Footer Jadual -->
        <div class="va-table-footer">
            <asp:Label ID="lblRowCount" runat="server"></asp:Label>
            <span><i class="bi bi-info-circle me-1"></i>Demo mode (Session data) &mdash; SQL Server connection in Step 3</span>
        </div>
    </div>

    <!-- Modal Tambah / Edit Tugasan -->
    <div class="modal fade" id="assignModal" tabindex="-1" aria-labelledby="assignModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header modal-header-navy">
                    <h5 class="modal-title fw-semibold" id="assignModalLabel">
                        <i class="bi bi-bus-front me-2"></i>
                        <asp:Literal ID="litModalTitle" runat="server" Text="Assign Vehicle &amp; Driver"></asp:Literal>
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
                            <label class="va-modal-label" for="txtTripCode">Trip Code</label>
                            <asp:TextBox ID="txtTripCode" runat="server" CssClass="form-control" placeholder="e.g. TRP-106"></asp:TextBox>
                        </div>

                        <div class="col-md-6">
                            <label class="va-modal-label" for="ddlStatus">Assignment Status</label>
                            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                                <asp:ListItem Text="On Duty" Value="On Duty" />
                                <asp:ListItem Text="Scheduled" Value="Scheduled" />
                                <asp:ListItem Text="Standby" Value="Standby" />
                                <asp:ListItem Text="Completed" Value="Completed" />
                                <asp:ListItem Text="Maintenance" Value="Maintenance" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-6">
                            <label class="va-modal-label" for="ddlVehicle">Vehicle</label>
                            <asp:DropDownList ID="ddlVehicle" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Toyota HiAce 14-Seater (WC 8821 K)" Value="Toyota HiAce 14-Seater|WC 8821 K|Shuttle Van|14" />
                                <asp:ListItem Text="Scania Touring 40-Seater (VDT 4019)" Value="Scania Touring 40-Seater|VDT 4019|Coach Bus|40" />
                                <asp:ListItem Text="Hino RM2 32-Seater (WQP 7732)" Value="Hino RM2 32-Seater|WQP 7732|Shuttle Bus|32" />
                                <asp:ListItem Text="Toyota Vellfire 7-Seater (VHG 5510)" Value="Toyota Vellfire 7-Seater|VHG 5510|MPV|7" />
                                <asp:ListItem Text="Nissan Urvan NV350 (BPL 2198)" Value="Nissan Urvan NV350|BPL 2198|Shuttle Van|14" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-6">
                            <label class="va-modal-label" for="ddlDriver">Assigned Driver</label>
                            <asp:DropDownList ID="ddlDriver" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Syahmi Hakim (012-445 8120)" Value="Syahmi Hakim|012-445 8120" />
                                <asp:ListItem Text="Hafiz Roslan (019-332 7741)" Value="Hafiz Roslan|019-332 7741" />
                                <asp:ListItem Text="Rizal Ahmad (017-610 2934)" Value="Rizal Ahmad|017-610 2934" />
                                <asp:ListItem Text="Zulhilmi Nasir (013-889 4502)" Value="Zulhilmi Nasir|013-889 4502" />
                                <asp:ListItem Text="Farid Iskandar (016-771 9033)" Value="Farid Iskandar|016-771 9033" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-12">
                            <label class="va-modal-label" for="ddlRoute">Shuttle Route</label>
                            <asp:DropDownList ID="ddlRoute" runat="server" CssClass="form-select">
                                <asp:ListItem Text="R-01: Main Lobby &rarr; KL Sentral" Value="R-01|Main Lobby → KL Sentral" />
                                <asp:ListItem Text="R-02: Convention Hall &rarr; KLIA Terminal 1" Value="R-02|Convention Hall → KLIA Terminal 1" />
                                <asp:ListItem Text="R-03: Resort Wing &rarr; City Centre" Value="R-03|Resort Wing → City Centre" />
                                <asp:ListItem Text="R-04: Main Lobby &rarr; Golf Club" Value="R-04|Main Lobby → Golf Club" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-4">
                            <label class="va-modal-label" for="txtTripDate">Trip Date</label>
                            <asp:TextBox ID="txtTripDate" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="va-modal-label" for="txtTripTime">Departure Time</label>
                            <asp:TextBox ID="txtTripTime" runat="server" TextMode="Time" CssClass="form-control"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="va-modal-label" for="txtSeats">Assigned Seats</label>
                            <asp:TextBox ID="txtSeats" runat="server" TextMode="Number" CssClass="form-control" placeholder="0"></asp:TextBox>
                        </div>

                        <div class="col-12">
                            <label class="va-modal-label" for="txtNotes">Remarks / Notes (Optional)</label>
                            <asp:TextBox ID="txtNotes" runat="server" TextMode="MultiLine" Rows="2" CssClass="form-control"
                                placeholder="e.g. VIP convention delegates pickup at Gate B"></asp:TextBox>
                        </div>
                    </div>
                </div>

                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnSave" runat="server" Text="Save Assignment" CssClass="btn btn-tdms-primary" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>
    </div>

</asp:Content>
