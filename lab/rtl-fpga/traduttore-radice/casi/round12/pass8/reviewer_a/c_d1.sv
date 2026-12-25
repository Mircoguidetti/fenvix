module d1(input clk, input i, input [1:0] j, input [31:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [31:0] v; always_comb begin v = d; v[j*8 +: 4] = we; v[j*8+6 +: 4] = ~we; v[{j,3'b111}] = 0; end
 assign y = v; assign z = v >> j;
endmodule
