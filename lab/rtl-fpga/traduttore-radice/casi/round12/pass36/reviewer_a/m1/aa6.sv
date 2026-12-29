module aa6(input logic clk, input logic [7:0] d, input logic [1:0] k, output logic [9:0] s); logic [7:0] p [4]; always_ff @(posedge clk) p[k]<=d; assign s = p.sum() with (10'(item)); endmodule
