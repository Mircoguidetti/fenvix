//C clk=4@0,ck=4@1 rst
module K3 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_1613002100(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [79:0] o, output [1:0] p); wire rst_n = ~rst;
logic [7:0] g1_q [0:3];
for (genvar g = 0; g < 4; g++) begin : g1 logic [7:0] t; if (g[0] == 1) begin : e always_ff @(posedge clk or negedge rst_n) if (!rst_n) g1_q[g] <= 8'(g * 7); else if ((f & b[3])) g1_q[g] <= b + t; end
  else begin : o always_ff @(posedge clk) g1_q[g] <= b ^ t; end
  assign t = g1_q[g] >> 1; end
wire [7:0] w0_ = g1[3].t;
logic [7:0] q2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 8'd244; else q2 <= q2;
wire [7:0] w1_ = q2;
wire k3; K3 #(3) k3_i(.ck(ck), .an(rst_n), .rn(k3));
logic [1:0] op2, on2; always_ff @(posedge clk or negedge rst_n) if (!rst_n) op2 <= 0; else op2 <= op2 == 2 ? 0 : op2 + 1; always_ff @(negedge clk or negedge rst_n) if (!rst_n) on2 <= 0; else on2 <= op2; wire oc2 = (op2 == 2) | (on2 == 2); logic [7:0] oq2; always_ff @(posedge oc2) oq2 <= oq2 + g1_q[1];
wire [7:0] w2_ = oq2;
logic [7:0] q4; always_ff @(posedge ck or negedge k3) if (!k3) q4 <= 8'd203; else if ((f | g1_q[2][4])) q4 <= (g1_q[0] & w0_);
assign o = {g1_q[0], g1_q[1], g1_q[2], g1_q[3], g1[3].t, w0_, q2, w1_, w2_, q4}; assign p = {1'b0, k3};
endmodule
