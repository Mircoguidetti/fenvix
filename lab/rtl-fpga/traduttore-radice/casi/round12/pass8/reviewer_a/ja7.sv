module ja7(input clk, input rst, input [31:0] a, b, input v, output logic [39:0] y, output logic [63:0] z);
 always_ff @(posedge clk) if (rst) y <= 0; else y <= {{32{a > b}}, b[7:0]}; assign z = {24'h0, y} + {{32{v == a[0]}}, 16'h8000};
endmodule
