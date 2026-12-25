module dw2(input clk, input en, input [7:0] a, b, output [7:0] y2, output logic [7:0] y3);
 logic [7:0] m1[4], m2[4]; logic [1:0] i; assign i = b[1:0];
 always_ff @(posedge clk) begin m1[i] <= a; m2[i] <= a; end
 assign y2 = m1[i] / m2[i];
 always_ff @(posedge clk) y3 <= m1[b[3:2]] / m2[b[3:2]];
endmodule
