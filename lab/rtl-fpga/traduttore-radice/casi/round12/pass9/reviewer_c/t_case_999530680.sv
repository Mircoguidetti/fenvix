// piece rb_g
module case_999530680_u0_in(input clk, input rn, input [7:0] a,b, input [3:0] c, input [15:0] d, input e, input signed [7:0] s, input [71:0] w, output [4:0] out0, output [7:0] out1, output [7:0] out2);
logic [4:0] p1; initial p1 = 5; logic [0:6] p2;
logic [7:0] g3;
logic [7:0] g4; initial g4 = 129;
always_comb {p1,p2} = (~(w[42+:12] ^ 12'(a)));
always_ff @(posedge clk or negedge rn) if (!rn) g3[0+:4] = 14; else if ((~(w[51] ? b[6] : c[0]))) g3[0+2'(2'(2'd3 | ({{1{1'b0}},e} * p1[0+:2])))] = d[7];
always @(posedge clk) if (((p1[3] ? e : s[2]) ^ (&d[5+:9]))) g3[4+2'(2'((~a[0+:2]) ^ (~{{1{1'b0}},e})))] = p1[2];
always_ff @(posedge clk) if (!rn) g4[0+:2] <= 0; else if (((d[4] + w[41]) & (c[0] + s[6]))) g4[0+1'(1'd1)] <= ((e ? s[5] : b[2]) & (c[0] ^ d[1]));
always_ff @(posedge clk) if (!rn) g4[2+:2] <= 2; else if (((|{{5{1'b0}},c}) ? s[4] : b[1])) g4[2+1'(1'(e & (e ^ a[5])))] <= ((g3 == g3) ^ (g3[2] ^ p1[4]));
always @(posedge clk) if (((b[4] ? c[3] : g3[0]) ^ b[0])) g4[4+1'(c[2])] <= (b[7] | d[14]) ^ g4[4];
always_ff @(posedge clk or negedge rn) if (!rn) g4[6+:2] <= 3; else if (((d[4] >> w[27+:3]) >> p1[3+:2])) g4[6+1'(1'(1'd0 << {{2{1'b0}},e}))] <= (1'd0 & c[3]) ^ g4[6];
assign out0 = p1;
assign out1 = g3;
assign out2 = g4;
endmodule

module case_999530680_u0(input  clk, input  rn, input [7:0] a, input [7:0] b, input [3:0] c, input [15:0] d, input  e, input signed [7:0] s, input [71:0] w, output [4:0] out00, output [7:0] out10, output [7:0] out20, output [4:0] out01, output [7:0] out11, output [7:0] out21); // verilator no_inline_module

 case_999530680_u0_in u0(.clk(clk), .rn(rn), .a(a), .b(b), .c(c), .d(d), .e(1'd1), .s({s[7:1],1'b1}), .w(72'd36829), .out0(out00), .out1(out10), .out2(out20));
 case_999530680_u0_in u1(.clk(clk), .rn(rn), .a(8'd60), .b(b), .c(4'd15), .d(d), .e(e), .s({s[7:1],1'b1}), .w(w), .out0(out01), .out1(out11), .out2(out21));
endmodule

// piece gz
module case_999530680_u1(input clk, input rst, input rn, input [7:0] a, input [7:0] b, input [2:0] i, input [2:0] j, input e, output [11:0] ov, output [11:0] ow, output [15:0] om, output [7:0] oq, output [7:0] oz); // verilator no_inline_module

typedef struct packed { logic [2:0] h; logic v; logic [3:0] l; } st;
logic [11:0] v; logic [11:0] w; logic [7:0] m[2]; logic [7:0] q; st z; logic [7:0] u[2]; st s; logic [7:0] t;
function automatic [7:0] f0(input [7:0] x); begin logic [7:0] y; y = x; if (y[4]) y = y >> 1; f0 = y ^ 238; end endfunction
function automatic [7:0] f1(input [7:0] x); begin for (int n=0;n<8;n++) f1[n] = x[7-n]; end endfunction
function automatic [7:0] f2(input [7:0] x); f2 = x ^ 64; endfunction
always @(posedge clk) begin if ((a[3:0] > b[3:0])) begin if (^a) begin v[1] <= (({7'd0,v[i]} + 8'd76) | b); end else begin v[1] <= ((8'd241 | m[i % 2]) + (e ? t : a)); end end else begin v[1] <= (a ^ {5'd0,i}); end  end
always @(posedge clk) begin q <= f0(({5'd0,z.h} | z));  end
always @(posedge clk) begin v[2] <= ((t & {5'd0,i}) | (v[7:0] | {5'd0,z.h})); case (i[1:0]) 0: v[0] <= (a[0] ? f1({5'd0,i}) : a); 1: v[0] <= (f0(v[3:0]) + {4'd0,w[11:8]}); default: v[0] <= (({j,i,2'd1} | {j,i,2'd1}) + ({4'd0,z.l} | w[7:0])); endcase v[0] <= ((v[3:0] >> i) << 1); m[i % 2][3:0] <= ((t - m[1]) + (b ^ {7'd0,v[i]})); if (^v[7:0]) begin if ((b != 0)) begin v[3] <= ((a[3:0] > b[3:0]) ? v[3:0] : z); end else begin v[3] <= (({7'd0,v[i]} << 1) >> i); end end else begin v[3] <= f1((m[i % 2] - a)); end v[3] <= (({7'd0,w[j]} & b) & f2({7'd0,w[j]}));  end
always @(posedge clk) begin m[j % 2][7:4] <= f2((u[0] ^ u[0])); if ((a[3:0] > b[3:0])) begin for (int n = 0; n < 3; n++) begin m[j % 2][7:4] <= ({5'd0,i} + (w[7:0] | {j,i,2'd1})); end end if (e) begin if (e) begin z.h <= m[0]; end else begin z.l <= ((a[3:0] > b[3:0]) ? {4'd0,z.l} : f0({j,i,2'd1})); end end if (b[i]) begin z.l <= {j,i,2'd1}; end  end
always @(posedge clk) begin v[11:4] <= {4'd0,z.l}; v[11:4] <= ({4'd0,v[11:8]} >> i);  end
always_ff @(posedge clk) u <= '{b, u[0]};
assign t = (a[0] ? m[0] : f0(q));
sub_case_999530680_u1 #(6) s0(clk, (8'd43 << 1), w[5:0]); sub_case_999530680_u1 #(6) s1(clk, w[7:0] ^ t, w[11:6]);
assign ov = v; assign ow = w; assign oq = q ^ t; assign oz = z ^ u[a[0]]; assign om = {m[0],m[1]};
endmodule
module sub_case_999530680_u1 #(parameter P=4)(input clk, input [7:0] d, output logic [P-1:0] q); always_comb begin q = 0; if (d[0]) q = d[7:1]; end endmodule

module case_999530680(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [4:0] o_w0_out00, output [7:0] o_w0_out10, output [7:0] o_w0_out20, output [4:0] o_w0_out01, output [7:0] o_w0_out11, output [7:0] o_w0_out21, output [11:0] o_w1_ov, output [11:0] o_w1_ow, output [15:0] o_w1_om, output [7:0] o_w1_oq, output [7:0] o_w1_oz);
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [4:0] w0_out00;
  wire [7:0] w0_out10;
  wire [7:0] w0_out20;
  wire [4:0] w0_out01;
  wire [7:0] w0_out11;
  wire [7:0] w0_out21;
  case_999530680_u0 u0(.clk(clk), .rn(bus0[5:5] ^ {d, e}), .a(bus0[13:6]), .b(bus0[22:15] ^ {d, e}), .c(bus0[5:2] ^ {d, e}), .d(bus0[15:0] ^ {d, e}), .e(bus0[17:17] ^ {d, e}), .s(bus0[22:15]), .w(bus0[23:0]), .out00(w0_out00), .out10(w0_out10), .out20(w0_out20), .out01(w0_out01), .out11(w0_out11), .out21(w0_out21));
  wire [65:0] bus1 = {w0_out00, w0_out10, w0_out20, w0_out01, w0_out11, w0_out21, bus0};
  wire [11:0] w1_ov;
  wire [11:0] w1_ow;
  wire [15:0] w1_om;
  wire [7:0] w1_oq;
  wire [7:0] w1_oz;
  case_999530680_u1 u1(.clk(clk), .rst(~bus1[61]), .rn(bus1[41:41] ^ {d, e}), .a(bus1[38:31] ^ {d, e}), .b(bus1[37:30]), .i(bus1[58:56]), .j(bus1[63:61]), .e(bus1[33:33]), .ov(w1_ov), .ow(w1_ow), .om(w1_om), .oq(w1_oq), .oz(w1_oz));
  assign o_w0_out00 = w0_out00;
  assign o_w0_out10 = w0_out10;
  assign o_w0_out20 = w0_out20;
  assign o_w0_out01 = w0_out01;
  assign o_w0_out11 = w0_out11;
  assign o_w0_out21 = w0_out21;
  assign o_w1_ov = w1_ov;
  assign o_w1_ow = w1_ow;
  assign o_w1_om = w1_om;
  assign o_w1_oq = w1_oq;
  assign o_w1_oz = w1_oz;
endmodule
