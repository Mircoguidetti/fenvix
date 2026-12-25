module bb5(input clk, input [3:0] a, input [31:0] d, output logic [31:0] y);
 integer i; logic [31:0] m [0:7];
 always_ff @(posedge clk) begin for (i=0;i<8;i=i+1) if (a == i) m[i] <= d; y <= m[a[2:0]]; end
endmodule
