module top(input clk, input clk2, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
 logic r; always_ff @(posedge clk2) r <= a[0];
 always_ff @(posedge clk or posedge r) if (r) y <= 0; else y <= y + a;
 always_ff @(posedge clk or negedge r) if (!r) z <= a; else z <= y;
endmodule
