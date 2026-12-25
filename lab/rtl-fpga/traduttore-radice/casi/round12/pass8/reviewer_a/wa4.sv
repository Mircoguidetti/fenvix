module wa4(input clk, input rst, input [31:0] d, input we, output logic [31:0] y);
 logic [31:0] sh [128]; always_ff @(posedge clk) if (we) begin sh[0] <= d; for (int i=1;i<128;i++) sh[i] <= sh[i-1]; end assign y = sh[127];
endmodule
