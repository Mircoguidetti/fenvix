//C clk=4@0 rst_n
module M2 #(parameter A = 3, D = 6)(input wk, rk, input we, re, input [1:0] be, input [A-1:0] wa, ra, input [15:0] wd, output logic [15:0] rd, output [15:0] pk);
  logic [15:0] m [0:D-1]; initial for (int i = 0; i < 6; i++) m[i] = 16'(i * 1176);
  always_ff @(posedge wk) if (we) begin if (be[0]) m[wa] <= wd; end
  
  logic [A-1:0] r_; always_ff @(posedge rk) r_ <= ra; assign rd = m[r_]; assign pk = m[2];
endmodule
module case_1611000028(input clk, input rst_n, input en, input f, input [7:0] a, input [7:0] b, output [55:0] o, output [0:0] p);
logic [7:0] l1a, l1b; always_latch if (clk) l1a = (b | a); always_latch if (!clk) l1b = l1a + 1;
wire [15:0] m2, m2_p; M2 m2_i(.wk(clk), .rk(clk), .we(l1a[0]), .re(en), .be({!f, f}), .wa((l1b ^ b)), .ra((a & l1b)), .wd({b, (a + l1b)}), .rd(m2), .pk(m2_p));
wire [7:0] m2_l = m2[7:0], m2_h = m2[15:8], m2_k = m2_p[7:0] ^ m2_p[15:8];
logic [7:0] q3 = 8'd252; always_ff @(posedge clk) q3 <= (b - l1b);
logic [7:0] q4 = 8'd224; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 8'd222; else q4 <= (b + m2_k);
assign o = {l1b, m2_h, m2_k, l1a, m2_l, q3, q4}; assign p = {1'b0};
endmodule
