module c9(input clk, input i, input [1:0] j, input [31:0] d, input [3:0] we, output logic [31:0] y, z);
 logic [15:0] v; always_comb begin v[7:0] = d[7:0]; v[{1'b0,j,1'b0}] = we[0]; end always_comb begin v[15:8] = d[15:8]; v[{1'b1,j,1'b1}] = we[1]; end
 assign y = v; assign z = v[d[3:0]];
endmodule
