module ca5 #(parameter D=4)(input logic clk, en, input logic [7:0] d, output logic [7:0] q); logic [D-1:0][7:0] sr; always_ff @(posedge clk) if (en) sr <= {sr[D-2:0], d}; assign q=sr[D-1]; endmodule
