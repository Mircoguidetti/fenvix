interface ifc(input logic clk); logic [7:0] a, b; modport m(input a, input b); endinterface
module sub(ifc.m p, output [7:0] y); assign y = p.a / p.b; endmodule
module dv4(input clk, input [7:0] a, input [1:0] s, output [7:0] y, output [7:0] z, output logic [7:0] w, output [15:0] o);
 ifc i(clk); assign i.a = a; assign i.b = a; sub u(i, y);
 wire [7:0] arr[2]; assign arr[0] = a; assign arr[1] = a; assign z = arr[0] / arr[1];
 always_comb begin automatic logic [7:0] t = a; w = 0; for (int k = 0; k < 2; k++) w = w + (t / a); end
 for (genvar g = 0; g < 2; g++) begin : G assign o[g*8 +: 8] = (a << g) / a; end
endmodule
