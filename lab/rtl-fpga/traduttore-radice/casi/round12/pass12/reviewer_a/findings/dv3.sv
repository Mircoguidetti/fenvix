module dv3(input clk, input en, input [7:0] a, b, output [7:0] y1, y2, output logic [7:0] y3, output [7:0] y4);
 logic [7:0] l1, l2; always_latch if (en) l1 = a; always_latch if (en) l2 = a;
 assign y1 = l1 / l2;
 logic [7:0] m1[4], m2[4]; logic [1:0] i; assign i = b[1:0];
 always_ff @(posedge clk) begin m1[i] <= a; m2[i] <= a; end
 assign y2 = m1[i] / m2[i];
 always_ff @(posedge clk) y3 <= m1[b[3:2]] / m2[b[3:2]];
 function automatic [7:0] f(input [7:0] p, input [7:0] q); return p / q; endfunction
 assign y4 = f(a, a) + f(b, a);
endmodule
