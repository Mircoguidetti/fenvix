// notes: apart_from_0 where the variable changes between the condition and the division
module d1(input [7:0] a, output logic [7:0] y); logic [7:0] k;
 always_comb begin k = 1; y = 0; if (k != 0) begin k = k - 1; y = a / k; end end endmodule
module d2(input [7:0] a, output logic [7:0] y); wire [7:0] k = 0;
 assign y = k == 0 ? 8'hff : a / k; endmodule
module d3(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] k = 1;
 always_ff @(posedge clk) y <= f(a, k); function automatic [7:0] f(input [7:0] a, input [7:0] n); f = 8'h5; if (n != 0) begin n = n - 1; f = a / n; end endfunction endmodule
module d4(input [7:0] a, output logic [7:0] y); wire [7:0] k = 0; logic [7:0] n;
 always_comb begin n = 3; y = 0; if (n) begin n = k; y = a % n; end end endmodule
module d5(input [7:0] a, output logic [7:0] y); wire [7:0] k = 0;
 assign y = !k ? a / k : 8'h1; endmodule
module d6(input [7:0] a, output logic [7:0] y); wire [7:0] k = 0;
 assign y = k != 0 ? 8'h1 : a / k; endmodule
module d7(input signed [7:0] a, output logic signed [7:0] y); wire signed [7:0] k = 0;
 assign y = (k == 0) ? 8'sh7 : a / (k); endmodule
module d8(input [7:0] a, output logic [7:0] y); wire [7:0] k = 0; logic [7:0] n;
 always_comb begin n = 3; y = 0; if (n != 0) begin for (int i = 0; i < 2; i++) begin y = y + a / n; n = k; end end end endmodule
