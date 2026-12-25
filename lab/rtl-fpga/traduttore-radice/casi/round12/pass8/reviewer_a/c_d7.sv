module d7(input clk, input [2:0] i, input [7:0] d, input [3:0] we, output logic [7:0] y, z);
 logic [7:0] m[2]; always_comb begin y = 0; m[1] = 4; if (we[0]) begin m[0] = d; y = m[0]; end else begin m[0] = 8'(d + m[1]); y = m[we[1]]; end z = m[we[2]]; end
endmodule
