//C clk=2@0 rst
module m_re4 #(parameter real F = 1.0, parameter real T = 0.5, parameter int unsigned HZ = 1000, BAUD = 115) (input clk, input logic [7:0] x, output logic [15:0] y, output logic p); localparam int D = $rtoi(F * T); localparam int unsigned DIV = (HZ + BAUD / 2) / BAUD; localparam int CW = $clog2(DIV + 1); localparam logic [15:0] KK = D[15:0]; logic [CW-1:0] n = '0; assign p = n == DIV - 1; always_ff @(negedge clk) n <= p ? '0 : n + 1'b1; always_ff @(negedge clk) if (p) y <= x * KK; else y <= y >> 1; endmodule
module z8122(input clk, rst, en, f, input [15:0] a, input signed [7:0] b, input [3:0] c, output [0:0] o_dd2x, output [3:0] o_dd2m, output [7:0] o_aq3z, output [7:0] o_aq3w, output [0:0] o_aq3e, output [15:0] o_re4y, output [0:0] o_re4p, output [7:0] o_sr5q, output [7:0] o_ts6q, output [7:0] o_ts6p, output [2:0] o_ts6n, output [7:0] o_aq7z, output [7:0] o_aq7w, output [0:0] o_aq7e);
wire cg1c = ~clk;
logic [3:0] cg1r; always_ff @(negedge clk) if (rst) cg1r <= 0; else cg1r <= 7'(b);
reg [3:0] dd2p, dd2n, dd2m; wire [3:0] dd2d = ((~(cg1r) << c) & 4'sd3); always @(posedge clk) begin dd2p <= dd2d; dd2m <= dd2n; end always @(negedge clk) dd2n <= ~dd2d; reg dd2t, dd2u; always @(posedge clk) dd2t <= ~dd2u; always @(negedge clk) dd2u <= dd2t ^ f; wire [3:0] dd2y = dd2t ? dd2p : dd2n; wire dd2x = dd2t ^ dd2u;
typedef logic [7:0] aq3a [2]; aq3a aq3x, aq3y; logic aq3e; always_ff @(negedge clk) if ((((dd2m > c) & dd2x) || !en)) aq3x <= aq3y; else aq3x[0] <= ((en ? (dd2x % 8'sd7) : dd2m) & (en ? $unsigned(cg1r) : 8'd61)); always_comb begin aq3y = aq3x; for (int j = 0; j < 1; j++) aq3y[j] = aq3x[j+1]; aq3y[1] = b; aq3e = aq3x == aq3y; end wire [7:0] aq3z = aq3y[0], aq3w = aq3x[1];
wire [15:0] re4y; wire re4p; m_re4 #(.F(12.5), .T(2), .HZ(1000), .BAUD(99)) u_re4(clk, '1, re4y, re4p);
reg [7:0] sr5q; wire sr5rn = ~rst; wire sr5s = en && f; always @(posedge clk or negedge sr5rn or posedge sr5s) if (!sr5rn) sr5q <= 0; else if (sr5s) sr5q <= '1; else sr5q <= 8'(8'd46);
logic [7:0] ts6q, ts6p; logic [2:0] ts6n; task automatic ts6up(input logic [7:0] v, input logic s); ts6q <= v; if (s) begin ts6n <= ts6n + 1; ts6p[0 +: 2] <= v[1:0]; end endtask task ts6cl; begin ts6n <= 0; ts6p <= ts6q; end endtask always_ff @(posedge clk) if (rst) begin ts6cl; ts6q <= '0; end else if (((~|aq3w) ^ ($unsigned(dd2m) >= 2'(aq3w)))) ts6up(8'(((b ^ (aq3e ? re4p : a)) ^ a)), (|re4y)); else case (ts6n) 3: ts6cl(); 4, 5: ts6up(ts6p ^ 1, 1); default: begin ts6up(.v(ts6q >> 1), .s(((~|a) || aq3e))); ts6p <= ~ts6p; end endcase
typedef logic [7:0] aq7a [2]; aq7a aq7x, aq7y; logic aq7e; always_ff @(posedge clk) if (en) aq7x <= aq7y; else aq7x[1] <= 8'(6'(dd2m)); always_comb begin aq7y = aq7x; for (int j = 0; j < 1; j++) aq7y[j] = aq7x[j+1]; aq7y[1] = ts6n[0:0]; aq7e = aq7x != aq7y; end wire [7:0] aq7z = aq7y[0], aq7w = aq7x[1];
assign o_dd2x = dd2x;
assign o_dd2m = dd2m;
assign o_aq3z = aq3z;
assign o_aq3w = aq3w;
assign o_aq3e = aq3e;
assign o_re4y = re4y;
assign o_re4p = re4p;
assign o_sr5q = sr5q;
assign o_ts6q = ts6q;
assign o_ts6p = ts6p;
assign o_ts6n = ts6n;
assign o_aq7z = aq7z;
assign o_aq7w = aq7w;
assign o_aq7e = aq7e;
endmodule
