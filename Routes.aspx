<%@ Page Title="Shuttle Routes" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Routes.aspx.cs" Inherits="FinalAssignmentWAD.Routes" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <link href="Styles/routes.css" rel="stylesheet" />
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <!-- Breadcrumb & Tajuk Halaman -->
    <div class="d-flex flex-wrap justify-content-between align-items-start gap-3 mb-4">
        <div>
            <div class="tdms-breadcrumb">
                <a href="Routes.aspx">TDMS</a> &rsaquo; Shuttle Routes
            </div>
            <h1 class="tdms-page-title">Shuttle Route Management</h1>
            <p class="tdms-page-subtitle">
                Configure shuttle corridors, intermediate stops, travel durations, and operating hours for Seri Harmoni.
            </p>
        </div>

        <asp:LinkButton ID="btnOpenNew" runat="server" CssClass="btn btn-tdms-primary d-inline-flex align-items-center gap-2" OnClick="btnOpenNew_Click">
            <i class="bi bi-plus-lg"></i>
            <span>New Route</span>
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
                <div class="rt-kpi-head">
                    <div class="kpi-label">Total Routes</div>
                    <span class="rt-kpi-icon rt-icon-blue"><i class="bi bi-signpost-split"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblTotalRoutes" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Registered shuttle corridors</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="rt-kpi-head">
                    <div class="kpi-label">Active Routes</div>
                    <span class="rt-kpi-icon rt-icon-green"><i class="bi bi-check-circle"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblActiveRoutes" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Operating daily schedules</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="rt-kpi-head">
                    <div class="kpi-label">Peak / Seasonal</div>
                    <span class="rt-kpi-icon rt-icon-teal"><i class="bi bi-clock-history"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblPeakSeasonal" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Event or peak-hour service</div>
            </div>
        </div>

        <div class="col-12 col-sm-6 col-xl-3">
            <div class="kpi-card">
                <div class="rt-kpi-head">
                    <div class="kpi-label">Maintenance / Inactive</div>
                    <span class="rt-kpi-icon rt-icon-red"><i class="bi bi-exclamation-triangle"></i></span>
                </div>
                <div class="kpi-value"><asp:Label ID="lblSuspendedRoutes" runat="server" Text="0"></asp:Label></div>
                <div class="kpi-sub">Temporarily suspended</div>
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
                            placeholder="Search code, origin, destination, or stop..."></asp:TextBox>
                    </div>
                </div>

                <div class="col-6 col-md-3 col-lg-3">
                    <asp:DropDownList ID="ddlFilterStatus" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Statuses" Value="" />
                        <asp:ListItem Text="Active" Value="Active" />
                        <asp:ListItem Text="Peak Only" Value="Peak Only" />
                        <asp:ListItem Text="Seasonal" Value="Seasonal" />
                        <asp:ListItem Text="Maintenance" Value="Maintenance" />
                        <asp:ListItem Text="Inactive" Value="Inactive" />
                    </asp:DropDownList>
                </div>

                <div class="col-6 col-md-3 col-lg-2">
                    <asp:DropDownList ID="ddlFilterCategory" runat="server" CssClass="form-select">
                        <asp:ListItem Text="All Categories" Value="" />
                        <asp:ListItem Text="Commuter Link" Value="Commuter Link" />
                        <asp:ListItem Text="Airport Transfer" Value="Airport Transfer" />
                        <asp:ListItem Text="City Shuttle" Value="City Shuttle" />
                        <asp:ListItem Text="Internal Resort" Value="Internal Resort" />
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

        <!-- Jadual Laluan Shuttle -->
        <div class="table-responsive">
            <table class="table tdms-table align-middle">
                <thead>
                    <tr>
                        <th>Route</th>
                        <th>Stops &amp; Coverage</th>
                        <th>Distance &amp; Time</th>
                        <th>Operating Schedule</th>
                        <th>Fare</th>
                        <th>Status</th>
                        <th class="text-end">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <asp:Repeater ID="rptRoutes" runat="server" OnItemCommand="rptRoutes_ItemCommand">
                        <ItemTemplate>
                            <tr>
                                <td>
                                    <div class="cell-primary">
                                        <span class="rt-code-badge"><%# Eval("RouteCode") %></span>
                                        <%# Eval("RouteName") %>
                                    </div>
                                    <div>
                                        <span class="rt-cat-pill"><%# Eval("Category") %></span>
                                    </div>
                                </td>
                                <td>
                                    <div class="cell-primary"><i class="bi bi-geo-alt me-1 text-primary"></i><%# Eval("StopCountText") %></div>
                                    <div class="rt-stops-text"><%# Eval("Stops") %></div>
                                </td>
                                <td>
                                    <div class="cell-primary"><%# Eval("DistanceDisplay") %></div>
                                    <div class="cell-secondary"><i class="bi bi-stopwatch me-1"></i><%# Eval("DurationDisplay") %></div>
                                </td>
                                <td>
                                    <div class="cell-primary"><%# Eval("Frequency") %></div>
                                    <div class="cell-secondary"><i class="bi bi-clock me-1"></i><%# Eval("OperatingHours") %></div>
                                </td>
                                <td>
                                    <span class='<%# Eval("FareCss") %>'><%# Eval("FareDisplay") %></span>
                                </td>
                                <td>
                                    <span class='status-badge <%# Eval("StatusCss") %>'><%# Eval("Status") %></span>
                                </td>
                                <td class="text-end text-nowrap">
                                    <asp:LinkButton ID="btnEdit" runat="server" CssClass="btn-action"
                                        CommandName="EditItem" CommandArgument='<%# Eval("RouteCode") %>' ToolTip="Edit route">
                                        <i class="bi bi-pencil-square"></i>
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnDelete" runat="server" CssClass="btn-action btn-action-delete"
                                        CommandName="DeleteItem" CommandArgument='<%# Eval("RouteCode") %>'
                                        OnClientClick="return confirm('Remove this shuttle route?');" ToolTip="Delete route">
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
        <asp:Panel ID="pnlEmpty" runat="server" Visible="false" CssClass="rt-empty">
            <i class="bi bi-signpost-2"></i>
            <div class="fw-semibold text-dark">No matching shuttle routes found</div>
            <div class="small">Try adjusting your search keywords or reset the filters.</div>
        </asp:Panel>

        <!-- Footer Jadual -->
        <div class="rt-table-footer">
            <asp:Label ID="lblRowCount" runat="server"></asp:Label>
            <span><i class="bi bi-info-circle me-1"></i>Demo mode (Session data) &mdash; SQL Server connection in Step 3</span>
        </div>
    </div>

    <!-- Modal Tambah / Edit Laluan -->
    <div class="modal fade" id="routeModal" tabindex="-1" aria-labelledby="routeModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content border-0 shadow">
                <div class="modal-header modal-header-navy">
                    <h5 class="modal-title fw-semibold" id="routeModalLabel">
                        <i class="bi bi-signpost-split me-2"></i>
                        <asp:Literal ID="litModalTitle" runat="server" Text="Add New Shuttle Route"></asp:Literal>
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
                            <label class="rt-modal-label">Route Code</label>
                            <asp:TextBox ID="txtRouteCode" runat="server" CssClass="form-control" placeholder="e.g. R-06" MaxLength="10"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="rt-modal-label">Category</label>
                            <asp:DropDownList ID="ddlCategory" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Commuter Link" Value="Commuter Link" />
                                <asp:ListItem Text="Airport Transfer" Value="Airport Transfer" />
                                <asp:ListItem Text="City Shuttle" Value="City Shuttle" />
                                <asp:ListItem Text="Internal Resort" Value="Internal Resort" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-4">
                            <label class="rt-modal-label">Route Status</label>
                            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select">
                                <asp:ListItem Text="Active" Value="Active" />
                                <asp:ListItem Text="Peak Only" Value="Peak Only" />
                                <asp:ListItem Text="Seasonal" Value="Seasonal" />
                                <asp:ListItem Text="Maintenance" Value="Maintenance" />
                                <asp:ListItem Text="Inactive" Value="Inactive" />
                            </asp:DropDownList>
                        </div>

                        <div class="col-md-6">
                            <label class="rt-modal-label">Origin Point</label>
                            <asp:TextBox ID="txtOrigin" runat="server" CssClass="form-control" placeholder="e.g. Main Lobby"></asp:TextBox>
                        </div>

                        <div class="col-md-6">
                            <label class="rt-modal-label">Destination Point</label>
                            <asp:TextBox ID="txtDestination" runat="server" CssClass="form-control" placeholder="e.g. Putrajaya Sentral"></asp:TextBox>
                        </div>

                        <div class="col-12">
                            <label class="rt-modal-label">Pickup &amp; Drop-off Stops</label>
                            <asp:TextBox ID="txtStops" runat="server" CssClass="form-control" placeholder="e.g. Main Lobby, Convention Hall, Putrajaya Sentral"></asp:TextBox>
                            <div class="rt-hint">Separate each stop with a comma (,).</div>
                        </div>

                        <div class="col-md-4">
                            <label class="rt-modal-label">Distance (km)</label>
                            <asp:TextBox ID="txtDistance" runat="server" TextMode="Number" step="0.1" min="0.1" CssClass="form-control" placeholder="e.g. 18.5"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="rt-modal-label">Est. Duration (mins)</label>
                            <asp:TextBox ID="txtDuration" runat="server" TextMode="Number" min="1" CssClass="form-control" placeholder="e.g. 35"></asp:TextBox>
                        </div>

                        <div class="col-md-4">
                            <label class="rt-modal-label">Fare (RM)</label>
                            <asp:TextBox ID="txtFare" runat="server" TextMode="Number" step="0.50" min="0" CssClass="form-control" placeholder="0 for complimentary"></asp:TextBox>
                        </div>

                        <div class="col-md-6">
                            <label class="rt-modal-label">Frequency</label>
                            <asp:TextBox ID="txtFrequency" runat="server" CssClass="form-control" placeholder="e.g. Every 30 mins"></asp:TextBox>
                        </div>

                        <div class="col-md-6">
                            <label class="rt-modal-label">Operating Hours</label>
                            <asp:TextBox ID="txtOperatingHours" runat="server" CssClass="form-control" placeholder="e.g. 06:00 – 23:00"></asp:TextBox>
                        </div>
                    </div>
                </div>

                <div class="modal-footer bg-light">
                    <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal">Cancel</button>
                    <asp:Button ID="btnSave" runat="server" Text="Save Route" CssClass="btn btn-tdms-primary" OnClick="btnSave_Click" />
                </div>
            </div>
        </div>
    </div>

</asp:Content>