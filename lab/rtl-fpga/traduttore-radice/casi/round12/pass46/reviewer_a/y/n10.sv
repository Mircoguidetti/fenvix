module n10(input clk, rst_n, en, input [7:0] a, b, input signed [7:0] s, t, input [3:0] i, output logic [15:0] q, o);
 logic signed [15:0] ac; always_ff @(posedge clk or negedge rst_n) if (!rst_n) ac <= 0; else if (en) ac <= ac + s * t; else ac <= ac >>> i; assign q = ac; assign o = s / (t | 1) + s % (t | 1);
endmodule
