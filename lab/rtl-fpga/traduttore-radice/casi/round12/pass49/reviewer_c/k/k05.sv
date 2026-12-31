//C k05 clk=2
// signed corner arithmetic in lanes: mixed signs, % and / by constants and variables, ** , shifts by negative, comparisons of mixed width, ternary with mixed sign
module k05(input clk, input signed [7:0] a, b, input [7:0] u, input [3:0] n, output logic signed [15:0] r0, r1, r2, r3, r4, r5, r6, output logic [15:0] r7, output logic [7:0] f, output logic signed [31:0] r8, r9);
  always_comb begin
    r0 = a / 8'sd3; r1 = a % 8'sd5; r2 = b == 0 ? '0 : a / b; r3 = b == 0 ? '0 : a % b; r4 = u + a; r5 = (n[0] ? a : u) >>> 1; r6 = -a * signed'({1'b0, u}); r7 = 16'(2 ** n[2:0]) + 16'(a <<< n[1:0]);
    f = {a < u, a < $signed(u), a > -1, 8'sd3 > b, $signed(a[3:0]) < $signed(b[3:0]), a[3:0] < b, (a - b) < 0, (a + 8'd1) > 0};
    r8 = {{24{a[7]}}, a} * b + 32'(signed'(u)); r9 = (32'(a) << 8 | 32'(u)) >>> n; end
endmodule
