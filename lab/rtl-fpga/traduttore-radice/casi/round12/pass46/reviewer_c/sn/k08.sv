module k08(input clk, input [3:0] a, output logic [15:0] y); // rom by case in a function, 4 entries of an array param
localparam logic [15:0] R [16] = '{0:16'd5, 3:16'hffff, 9:16'd77, default:16'd1}; always_ff @(posedge clk) y <= R[a] ^ R[a ^ 4'd1]; endmodule
