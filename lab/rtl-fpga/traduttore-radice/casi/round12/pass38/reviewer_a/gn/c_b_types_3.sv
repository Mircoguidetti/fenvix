//C clk=2 rst_n
module c_b_types_3(input clk, rst_n, input [7:0] a, b, input signed [7:0] sa, input signed [4:0] sb, input [3:0] s, input [1:0] i, j, input [2:0] k, input [39:0] w, output [2:0] o0_0, output [35:0] o1_0, output [35:0] o2_0, output [35:0] o2_1, output [35:0] o2_2, output [35:0] o2_3, output [39:0] e0, e1);
  typedef logic signed [6:-2] ep0_t;
  typedef ep0_t [3:0] p0_t;
  typedef struct packed { p0_t f0; } ins1_t;
  typedef union packed { logic [35:0] raw; ins1_t s; } s1_t;
  logic [3:5] v0;
  s1_t v1;
  s1_t v2 [0:3];
  logic [2:0] tmp0;
  always_ff @(posedge clk) begin if ((sb >= a)) begin v0 <= v2[{1'b0,s[0]}]; end else begin v0 <= (40'({<<4{w}}) >> 0); end v0 <= v2[0]; v0 <= v1.raw; end
  assign o0_0 = v0;
  logic [2:0] tmp1;
  always_ff @(posedge clk) begin case (s) 1: v1.s.f0[i] <= v0[5]; 2,3: v1 <= v0; default: v1.raw <= v2[2].s.f0[{1'b0,s[0]}]; endcase end
  assign o1_0 = v1;
  logic [2:0] tmp2;
  always @(posedge clk) begin s1_t t; t = v2[i].raw; if (a) begin v2[j].raw <= v2[2'(k)].s.f0; end else begin v2[i].s.f0 <= 4'sd5; end v2[2'(k)].s.f0 <= t; end
  assign o2_0 = v2[0];
  assign o2_1 = v2[1];
  assign o2_2 = v2[2];
  assign o2_3 = v2[3];
  assign e0 = (12'h5a5 & w[k*4 +: 6]); assign e1 = b;
endmodule
