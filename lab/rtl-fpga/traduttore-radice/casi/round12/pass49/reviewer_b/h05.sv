//C clk=2
module h05(input clk, input we, input [3:0] a, input [7:0] d, input [2:0] b, output logic [7:0] y, output logic [3:0] z, output logic [7:0] q);
 // loops that never start, partially driven wires, defaults with '1
 parameter L = 0; parameter [7:0] D = '1; parameter E = '1; wire [7:0] w; assign w[3:0] = a; logic [7:0] t; integer i; always @* begin t = d; for (i = 0; i < L; i = i + 1) t = t ^ w; end assign y = t; assign z = w[5:2]; always_ff @(posedge clk) q <= we ? D : E;
endmodule
module h05t(input clk, input we, input [3:0] a, input [7:0] d, input [2:0] b, output logic [7:0] y, y2, output logic [3:0] z, z2, output logic [7:0] q, q2);
 h05 #(.E(b_p() ? 8'd255 : 8'd1)) u(.*); h05 #(.D(8'hff), .E(1)) v(.clk, .we, .a, .d, .b, .y(y2), .z(z2), .q(q2)); function bit b_p(); return 1; endfunction
endmodule
