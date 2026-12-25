module jj4(input clk, input signed [15:0] a, b, output logic signed [31:0] y, output logic signed [31:0] acc, output logic [15:0] r); logic signed [15:0] c [0:3]; initial begin c[0] = -32768; c[1] = 32767; c[2] = 1; c[3] = -1; end
 always_ff @(posedge clk) begin acc <= a * c[b[1:0]] + acc; y <= c[a[1:0]] * c[b[1:0]] + c[0] * c[0]; r <= (c[a[1:0]] * b + 16'sd16384) >>> 15; end endmodule
