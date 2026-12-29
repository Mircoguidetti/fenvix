module w3(input logic clk, input logic [511:0] a, b, input logic [8:0] s, input logic [3:0] l, output logic [511:0] q, m, output logic [9:0] pc, output logic [8:0] fz, output logic lt, eq, output logic [31:0] w, output logic [1023:0] pr);
 always_ff @(posedge clk) begin q <= a << s; m <= $signed(a) >>> s; w <= a[l*32 +: 32]; lt <= $signed(a) < $signed(b); eq <= a == b; pr <= {512'b0,a} * b[63:0]; end
 always_comb begin pc = 0; for (int i=0;i<512;i++) pc += a[i]; fz = '1; for (int i=511;i>=0;i--) if (!a[i]) fz = i; end endmodule
