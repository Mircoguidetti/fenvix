module pa3(input clk, input [7:0] a, b, input [31:0] e, output logic [31:0] y, z); wire [95:0] t = {b, {32{a<b}}, 24'(a), e}; assign y = t[95:64]; assign z = t[90:59]; endmodule
