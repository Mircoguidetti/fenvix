module a147(input clk, input ck2, input rn, input en, input [32:0] a, b, input [3:0] i, output logic [32:0] q1, q2, q3);
 
 logic [32:0] t; assign t = a ^ b;
 logic signed [32:0] h [0:6];
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[0] <= 3; end else begin if (en) h[0] <= h[1]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[1] <= 2; end else begin if (en) h[1] <= (h[2] ^ h[0]); end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[2] <= 1; end else begin h[2] <= b; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[3] <= 1; end else begin h[3] <= h[1]; end
 always_ff @(posedge clk or negedge rn) if (!rn) begin h[4] <= 2; end else begin if (en) h[4] <= a; end
 always_ff @(negedge clk or negedge rn) if (!rn) begin h[6] <= 0; end else begin if (en) h[6] <= t; end
 assign h[5] = h[2];
 assign q1 = h[i];
 assign q2 = h[6];
 assign q3 = h[2];
endmodule
