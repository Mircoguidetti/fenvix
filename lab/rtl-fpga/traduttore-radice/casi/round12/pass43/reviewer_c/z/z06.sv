module z06(input clk, input [63:0] a, b, input [1:0] m, output logic [63:0] y, output logic [127:0] p, output logic [64:0] s); // 64-bit math
 always_ff @(posedge clk) begin p <= a * b; s <= a + b; case (m) 0: y <= $signed(a) >>> b[5:0]; 1: y <= $signed(a) < $signed(b) ? a : b; 2: y <= ($signed({{64{a[63]}}, a}) * $signed({{64{b[63]}}, b})) >>> 64; 3: y <= a - {63'b0, b[0]}; endcase end endmodule
