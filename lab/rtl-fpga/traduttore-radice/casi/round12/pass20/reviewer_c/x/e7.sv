module c #(parameter INIT = 0)(input clk, input a, output logic q); initial q = INIT; always_ff @(posedge clk) q <= a ^ (~INIT == 0); endmodule
module t_e7(input clk, input a, output o); localparam [1:0] K = 2'b10; c #(.INIT(K[0])) u(clk, a, o); endmodule
