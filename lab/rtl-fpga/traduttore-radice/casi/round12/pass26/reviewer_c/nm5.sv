module nm5(input clk, input [0:7] a, input [8:1] b, input [-1:-8] c, input signed [3:-4] d, output logic [0:7] q, output logic [-3:4] r, output logic s [3:1]); 
always_ff @(posedge clk) begin q <= {a[0:3], b[4:1]}; r <= c + d; r[-3] <= a[7]; q[a[5:7]] <= c[-2]; s[1] <= d[-4]; s[b[2:1]] <= b[8]; s[3] <= c[-8]; end endmodule
