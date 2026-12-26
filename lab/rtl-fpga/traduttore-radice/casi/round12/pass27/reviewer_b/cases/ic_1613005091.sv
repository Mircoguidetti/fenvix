//C clk=4@0,ck=4@1 rst
module K1(input ck, input ck2, input rn, input [7:0] d, output logic [7:0] q); logic [7:0] g1, g2; logic [7:0] n; always_ff @(posedge ck or negedge rn) if (!rn) n <= 0; else n <= n + d; always_ff @(posedge ck2 or negedge rn) if (!rn) {q, g2, g1} <= 0; else {q, g2, g1} <= {g2, g1, n ^ (n >> 1)}; endmodule
module K2 #(parameter D = 2)(input ck, input an, output rn); logic [D-1:0] s; always_ff @(posedge ck or negedge an) if (!an) s <= '0; else s <= {s[D-2:0], 1'b1}; assign rn = s[D-1]; endmodule
module case_1613005091(input clk, input ck, input rst, input en, input f, input [7:0] a, input [7:0] b, output [39:0] o, output [1:0] p); wire rst_n = ~rst;
wire [7:0] k1; K1 k1_i(clk, ck, rst_n, (a | a), k1);
wire [7:0] w0_ = k1;
wire k2; K2 #(2) k2_i(.ck(ck), .an(rst_n), .rn(k2));
wire [7:0] w1_ = w0_;
logic [7:0] la2 [0:3]; logic [1:0] lw2; logic [7:0] ld2; logic le2; always_ff @(posedge clk) begin lw2 <= 2'({w0_[3:0], a[7:4]}); ld2 <= {a[2:0], k1[7:4]}; le2 <= !k2; end for (genvar g = 0; g < 4; g++) begin : lg2 wire ws = le2 & (lw2 == g) & ~clk; always_latch if (ws) la2[g] <= ld2; end
wire [7:0] w2_ = (la2[2'(b)] ^ la2[2]);
logic [7:0] q3 = 8'd119; always_ff @(negedge ck or negedge k2) if (!k2) q3 <= 8'd14; else q3 <= (q3 ^ w0_);
assign o = {k1, w0_, w1_, w2_, q3}; assign p = {1'b0, k2};
endmodule
