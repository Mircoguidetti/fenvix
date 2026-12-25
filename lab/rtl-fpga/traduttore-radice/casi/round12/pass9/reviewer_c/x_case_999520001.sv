// piece gz
module case_999520001_u0(input clk, input rst, input rn, input [7:0] a, input [7:0] b, input [2:0] i, input [2:0] j, input e, output [7:0] ov, output [7:0] ow, output [15:0] om, output [7:0] oq, output [7:0] oz);
typedef struct packed { logic [2:0] h; logic v; logic [3:0] l; } st;
logic [7:0] v; logic [7:0] w; logic [7:0] m[2]; logic [7:0] q; st z; logic [7:0] u[2]; st s; logic [7:0] t;
function automatic [7:0] f0(input [7:0] x); begin f0 = 0; for (int n=0;n<8;n++) if (x[n]) f0 = f0 + n; end endfunction
function automatic [7:0] f1(input [7:0] x); begin logic [7:0] y; y = x; if (y[3]) y = y >> 1; f1 = y ^ 35; end endfunction
function automatic [7:0] f2(input [7:0] x); begin f2 = 0; for (int n=0;n<8;n++) if (x[n]) f2 = f2 + n; end endfunction
always @(posedge clk or posedge rst) begin if (rst) begin v <= 1; end else begin v <= (f0({4'd0,w[7:4]}) ^ (t << 1));  end end
always_comb begin m[i % 2] = f2(a); m[0] = {4'd0,v[7:4]}; m[i % 2] = ((a - {4'd0,z.l}) ^ (8'd126 << 1));  end
always @(posedge clk) begin begin automatic logic [7:0] tt = f2(t); q <= ((b[i] ? m[0] : m[0]) - (a & tt)); q <= ((t << 1) + (^a ? {5'd0,z.h} : {5'd0,i})); z.l[1:0] <= (tt | ({4'd0,w[7:4]} - {5'd0,i})); z.l[1:0] <= ((a[0] ? b : tt) >> i);  end end
always @(negedge clk) begin if ((a[3:0] > b[3:0])) begin z.l[3:2] <= m[i % 2]; end else begin if ((a[3:0] > b[3:0])) begin z.h <= (({5'd0,z.h} & {5'd0,z.h}) - v[3:0]); end end  end
always_comb begin u[0] = ({j,i,2'd1} >> i); u[1] = u[0] ^ 8'd30; end
assign t = f2(u[1]);
assign w = {v[3:0],v[7:4]} ^ t;
assign ov = v; assign ow = w; assign oq = q ^ t; assign oz = z ^ u[a[0]]; assign om = {m[0],m[1]};
endmodule
module sub_case_999520001_u0 #(parameter P=4)(input clk, input [7:0] d, output logic [P-1:0] q); always_ff @(posedge clk) begin q = d; q[0] = ^d; end endmodule

// piece gpart
module case_999520001_u1(input clk, input [3:0] a, input [3:0] b, input [3:0] s, output reg [6:0] q0, output reg [6:0] q1, output [2:0] z);
  reg [3:0] t; integer i; assign z = t[2:0];
  always @* begin t[2:0] = (a[2:0] ^ b[2:0]); t[2:0] = {3{s[1]}}; if (s[2]) q0 = t[s[1:0]]; else q0 = t[2:0]; t[2:2] = a[0:0]; if (s[1]) q1 = ^t; else q1 = t; t[0:0] = a[0:0]; t[1:1] = b[0:0]; end
  always @* begin t[3:3] = (a[0:0] ^ b[0:0]); if (s[0]) t[3] = b[0]; end
endmodule

module case_999520001(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [7:0] o_w0_ov, output [7:0] o_w0_ow, output [15:0] o_w0_om, output [7:0] o_w0_oq, output [7:0] o_w0_oz, output [6:0] o_w1_q0, output [6:0] o_w1_q1, output [2:0] o_w1_z);
  wire [23:0] bus0 = {d, e};
  wire [7:0] w0_ov;
  wire [7:0] w0_ow;
  wire [15:0] w0_om;
  wire [7:0] w0_oq;
  wire [7:0] w0_oz;
  case_999520001_u0 u0(.clk(clk2), .rst(~rst_n), .rn(bus0[7:7]), .a(bus0[18:11]), .b(bus0[16:9]), .i(bus0[14:12]), .j(bus0[13:11]), .e(bus0[9:9]), .ov(w0_ov), .ow(w0_ow), .om(w0_om), .oq(w0_oq), .oz(w0_oz));
  wire some0 = w0_ov[0];
  wire [71:0] bus1 = {w0_ov, w0_ow, w0_om, w0_oq, w0_oz, bus0};
  wire [6:0] w1_q0;
  wire [6:0] w1_q1;
  wire [2:0] w1_z;
  case_999520001_u1 u1(.clk(clk), .a(bus1[47:44]), .b(bus1[24:21]), .s(bus1[30:27]), .q0(w1_q0), .q1(w1_q1), .z(w1_z));
  assign o_w0_ov = w0_ov;
  assign o_w0_ow = w0_ow;
  assign o_w0_om = w0_om;
  assign o_w0_oq = w0_oq;
  assign o_w0_oz = w0_oz;
  assign o_w1_q0 = w1_q0;
  assign o_w1_q1 = w1_q1;
  assign o_w1_z = w1_z;
endmodule
