module sa28(input clk, input [3:0] d, output logic [3:0] q); wire [3:0] w; subsa28 u(.clk, .d, .q(w)); always_ff @(posedge clk) begin u.r <= d; q <= w; end endmodule
module subsa28(input clk, input [3:0] d, output [3:0] q); logic [3:0] r; assign q = r; endmodule
