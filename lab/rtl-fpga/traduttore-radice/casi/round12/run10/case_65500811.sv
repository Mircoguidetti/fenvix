//C clk=2 rst_n
module case_65500811(input clk, rst_n, input [7:0] a, b, input signed [7:0] sa, input signed [4:0] sb, input [3:0] s, input [1:0] i, j, input [2:0] k, input [39:0] w, output [131:0] o0_0, output [131:0] o0_1, output [131:0] o0_2, output [46:0] o1_0, output [46:0] o1_1, output [131:0] o2_0, output [131:0] o2_1, output [131:0] o2_2, output [39:0] e0, e1);
  typedef struct packed signed { logic [-2:-2] f0; logic [0:7] f1; logic signed [3:0] f2; } s0_t;
  typedef struct packed { logic signed [2:0] f0; s0_t f1; } s1_t;
  typedef struct packed { logic [0:8] f0; logic [0:0] f1; logic [3:11] f2; } s2_t;
  typedef logic signed [2:0] ep3_t;
  typedef ep3_t [0:-2] p3_t;
  typedef struct packed { s2_t f0; p3_t f1; } s4_t;
  typedef struct packed { s1_t f0; s4_t f1; logic [2:0] f2; } s5_t;
  typedef logic [32:0] ep6_t;
  typedef ep6_t [-2:-1] p6_t;
  typedef p6_t ep7_t;
  typedef ep7_t [0:1] p7_t;
  p7_t v0 [2:0];
  s5_t v1 [1:2];
  p7_t v2 [1:3];
  logic [2:0] tmp0;
  always_ff @(posedge clk) begin v0[0] <= $signed(v2[int'(j)+(1)]); end
  assign o0_0 = v0[0];
  assign o0_1 = v0[1];
  assign o0_2 = v0[2];
  logic [2:0] tmp1;
  always @(posedge clk) begin s5_t t; t = v1[2]; v1[int'(j)+(1)] <= {a,b}; v1[1] <= t; end
  assign o1_0 = v1[1];
  assign o1_1 = v1[2];
  logic [2:0] tmp2;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v2 <= '{default: '0}; end else begin case (i) 1: v2[int'(j)+(1)][0][$signed({1'b0,i})+(-2)] <= s; 2,3: v2[1][0][int'(s[0])+(-2)][3] <= -3; default: v2[int'(s[0])+(1)][2'(k)][int'(j)+(-2)] <= 7'(({w, s, {2{k}}} * (-3 & {a,b}))); endcase v2[int'(s[0])+(1)][0][$signed({1'b0,i})+(-2)] <= v2[$signed({1'b0,i})+(1)]; end
  assign o2_0 = v2[1];
  assign o2_1 = v2[2];
  assign o2_2 = v2[3];
  assign e0 = 12'h5a5; assign e1 = $onehot0(s);
endmodule
