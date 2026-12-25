module bb3(input clk, input [3:0] a, input [31:0] d, output logic [31:0] y);
 logic [3:0] wp=0; logic [31:0] m [0:7];
 always_ff @(posedge clk) begin wp <= wp + 1; m[wp[2:0]] <= d; y <= m[a[2:0]]; end
endmodule
