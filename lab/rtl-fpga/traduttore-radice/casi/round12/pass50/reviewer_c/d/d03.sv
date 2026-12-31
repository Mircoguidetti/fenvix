// NVDLA-like: pipe skid by ands and ors, casez on masks, x in the default, cfg registers with two groups (ping-pong), pointers of the producer and the consumer, slcg
module CKLNQD12 (TE, E, CP, Q); input TE, E, CP; output Q; reg qd; always @(CP or E or TE) if (!CP) qd <= E | TE; assign Q = CP & qd; endmodule
module d03_skid #(parameter W = 64) (nvdla_core_clk, nvdla_core_rstn, di_pvld, di_prdy, di_pd, do_pvld, do_prdy, do_pd);
input nvdla_core_clk, nvdla_core_rstn, di_pvld, do_prdy; input [W-1:0] di_pd; output di_prdy, do_pvld; output [W-1:0] do_pd;
reg skid_flop_di_prdy, skid_valid, pipe_valid; reg [W-1:0] skid_data, pipe_data; wire skid_catch, skid_ready, pipe_ready, skid_pvld; wire [W-1:0] skid_pd; reg p_rdy;
assign skid_catch = di_pvld && skid_flop_di_prdy && !pipe_ready; assign skid_ready = skid_valid ? pipe_ready : !skid_catch;
always @(posedge nvdla_core_clk or negedge nvdla_core_rstn) begin if (!nvdla_core_rstn) begin skid_valid <= 1'b0; skid_flop_di_prdy <= 1'b1; end else begin skid_valid <= skid_valid ? !pipe_ready : skid_catch; skid_flop_di_prdy <= skid_ready; end end
always @(posedge nvdla_core_clk) begin
// VCS sop_coverage_off
skid_data[W-1:0] <= (skid_catch) ? di_pd[W-1:0] : skid_data[W-1:0];
// VCS sop_coverage_on
end
assign skid_pvld = (skid_flop_di_prdy) ? di_pvld : skid_valid; assign skid_pd = (skid_flop_di_prdy) ? di_pd : skid_data; assign di_prdy = skid_flop_di_prdy;
always @(posedge nvdla_core_clk or negedge nvdla_core_rstn) begin if (!nvdla_core_rstn) pipe_valid <= 1'b0; else pipe_valid <= (pipe_ready) ? skid_pvld : 1'd1; end
always @(posedge nvdla_core_clk) pipe_data <= (pipe_ready && skid_pvld) ? skid_pd : pipe_data;
assign pipe_ready = do_prdy || !pipe_valid; assign do_pvld = pipe_valid; assign do_pd = pipe_data;
endmodule
module d03 (input nvdla_core_clk, nvdla_core_rstn, input reg_wr, input [11:0] reg_addr, input [31:0] reg_wdat, output reg [31:0] reg_rdat, input dat_pvld, output dat_prdy, input [63:0] dat_pd, input [7:0] dat_mask, output acc_pvld, input acc_prdy, output [87:0] acc_pd, input layer_done, output reg cons);
reg prod; reg [1:0] op_en; reg [15:0] d0_wt [0:7]; reg [15:0] d1_wt [0:7]; reg [4:0] d0_trunc, d1_trunc; wire clk_g; wire op = op_en[cons];
CKLNQD12 u_ck (.TE(1'b0), .E(op | layer_done), .CP(nvdla_core_clk), .Q(clk_g)); integer k;
always @(posedge nvdla_core_clk or negedge nvdla_core_rstn) begin if (!nvdla_core_rstn) begin prod <= 1'b0; op_en <= 2'b0; cons <= 1'b0; d0_trunc <= 5'b0; d1_trunc <= {5{1'b0}}; for (k = 0; k < 8; k = k + 1) begin d0_wt[k] <= {16{1'b0}}; d1_wt[k] <= {16{1'b0}}; end end
 else begin if (reg_wr & (reg_addr[11:0] == 12'h004)) prod <= reg_wdat[0]; if (reg_wr & (reg_addr == 12'h008)) op_en[prod] <= reg_wdat[0]; if (layer_done) begin op_en[cons] <= 1'b0; cons <= ~cons; end
 if (reg_wr && reg_addr[11:5] == 7'h1) begin if (prod) d1_wt[reg_addr[4:2]] <= reg_wdat[15:0]; else d0_wt[reg_addr[4:2]] <= reg_wdat[15:0]; end if (reg_wr & reg_addr == 12'h00c) begin if (prod) d1_trunc <= reg_wdat[4:0]; else d0_trunc <= reg_wdat[4:0]; end end end
always @(reg_addr or prod or op_en or cons or d0_wt[0] or d1_wt[0] or d0_trunc or d1_trunc) begin case (reg_addr) 12'h000: reg_rdat = {15'b0, cons, 15'b0, prod}; 12'h004: reg_rdat = {{31{1'b0}}, prod}; 12'h008: reg_rdat = {31'b0, op_en[prod]}; 12'h020: reg_rdat = prod ? d1_wt[0] : d0_wt[0]; 12'h00c: reg_rdat = {27'b0, (prod ? d1_trunc : d0_trunc)}; default: reg_rdat = {32{1'b0}}; endcase end
reg signed [31:0] pp [0:7]; reg signed [35:0] sum; reg [31:0] tr; reg [35:0] res; reg grd, sat; reg pv; reg [7:0] pm; reg [55:0] lz; integer i; wire o_rdy; wire signed [15:0] wt [0:7]; genvar g;
generate for (g = 0; g < 8; g = g + 1) begin : gw assign wt[g] = cons ? d1_wt[g] : d0_wt[g]; end endgenerate
assign dat_prdy = op & (~pv | o_rdy);
always @(posedge clk_g or negedge nvdla_core_rstn) if (!nvdla_core_rstn) pv <= 1'b0; else if (dat_pvld & dat_prdy) pv <= 1'b1; else if (o_rdy) pv <= 1'b0;
always @(posedge clk_g) if (dat_pvld & dat_prdy) begin pm <= dat_mask; for (i = 0; i < 8; i = i + 1) pp[i] <= dat_mask[i] ? $signed(dat_pd[8*i +: 8]) * wt[i] : 32'b0; end
always @(pp[0] or pp[1] or pp[2] or pp[3] or pp[4] or pp[5] or pp[6] or pp[7] or cons or d0_trunc or d1_trunc) begin sum = 36'b0; for (i = 0; i < 8; i = i + 1) sum = sum + pp[i]; {res, grd} = ($signed({sum, 1'b0}) >>> (cons ? d1_trunc : d0_trunc)); tr = res[31:0] + {31'b0, grd}; sat = !((&res[35:31]) | (~|res[35:31])); if (sat) tr = {res[35], {31{~res[35]}}}; end
always @(pm) begin casez (pm) 8'b???????1: lz = 56'h1; 8'b??????10: lz = 56'h2; 8'b?????100: lz = 56'h3; 8'b????1000: lz = 56'h4; 8'b???10000: lz = 56'h5; 8'b0: lz = 56'h0;
//VCS coverage off
default: lz = 56'h7;
endcase end
d03_skid #(88) u_s (.nvdla_core_clk(clk_g), .nvdla_core_rstn(nvdla_core_rstn), .di_pvld(pv), .di_prdy(o_rdy), .di_pd({lz, tr}), .do_pvld(acc_pvld), .do_prdy(acc_prdy), .do_pd(acc_pd));
endmodule
