interface bi_f_gen_iface2 #(parameter W = 4)(input clk); logic [W-1:0] x; logic [W-1:0] n; assign n = ~x + 1; endinterface
module mm_f_gen_iface2(bi_f_gen_iface2 o, input [7:0] d); assign o.x = d; endmodule
module f_gen_iface2(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p); bi_f_gen_iface2 #(6) k(clk); mm_f_gen_iface2 mm(k, d); always_ff @(posedge clk) begin q <= k.n; p <= k.x; end endmodule
