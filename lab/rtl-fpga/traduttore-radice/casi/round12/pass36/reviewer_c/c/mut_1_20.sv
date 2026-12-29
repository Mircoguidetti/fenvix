module t(input logic clk, input logic we, input logic [3:0] a, input logic [7:0] d, output logic [7:0] q); reg [7:0] m [1:12]; always @(posedge clk) if (!we) m[a] <= d; assign q = m[a]; endmodule
