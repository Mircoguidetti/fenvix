//C clk=2
module t7(input clk, input rst, input i1, input [1:0] i2, input [2:0] i3, input logic  [3:0] a0 , input logic  [15:0] a1 , output logic [63:0] o_s1, output logic [29:0] o_s2, output logic [53:0] o_v7, output logic [53:0] z1, output logic [15:0] z2,z3,z4,z5);
typedef struct packed  { logic  [4:1] f0 ; logic  [1:-2] f1 ; logic signed [7:0] f2 ; } st1_t;   typedef struct packed  { logic  [2:0][7:0] f0 ; logic  [1:0][2:0] f1 ; } st2_t;   typedef struct packed  { logic signed [7:3] f0 ; logic  [3:0] f1 ; logic  [7:3] f2 ; logic  [3:0] f3 ; } st6_t;
logic  [5:3] s0 [0:3];   st1_t [0:3] s1 ;   st2_t s2; logic signed [6:3] v3 ;   logic  [2:-2] v4 ;   logic  [8:0] v5 ;   st6_t  v7 [2:0];
always_comb begin     v5 = 9'((a1 - a0)); {<<{v3, v4}} = v5;     v3[3 +: 1] = $signed($signed(s1[2].f2));     v7 = '{0: s1[i2].f1, default: st6_t'{(v3 ** 1), {1{v5}}, (s1 & v5[4 +: 2]), (s2 | s1)}};   end
always_ff @(posedge clk) if (rst) begin s0 <= '{default: '0}; s1 <= 0; s2 <= 0; end else begin
 if ($signed(v5[5])) s2.f1[1] <= s0[2];
 if (a0[1:1]) s1[0:3] <= '{0: (a0 & v5), default: '{(16'hbb92 + s0[2][3 +: 3]), $unsigned(v3[5 -: 1]), (s2 >>> i1)}};
 s0[0] <= 8'($onehot0((s2.f1[0][2] | a0)));   end
assign o_s1 = {s1};   assign o_s2 = {s2}; assign o_v7 = {v7[2], v7[1], v7[0]}; assign {z2,z3,z4,z5} = {s1[0],s1[1],s1[2],s1[3]};
endmodule
