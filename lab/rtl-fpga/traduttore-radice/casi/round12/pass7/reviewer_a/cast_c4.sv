module t(input clk, input [15:0] d, input [1:0] i, j, output logic [47:0] y);
 logic [15:0] h [4]; always_ff @(posedge clk) h[i] <= d;
 always_ff @(posedge clk) begin logic [31:0] p; p = h[i] * h[j]; y <= y + p; end
endmodule
