module e1(input [7:0] a, output logic [7:0] y); wire [7:0] k = 0; logic [7:0] n;
 always_comb begin n = 3; y = 0; if (n != 0) begin n = k; y = a / n + 8'h5; end end endmodule
module e2(input [7:0] a, output logic [7:0] y); wire [7:0] k = 0;
 function automatic [7:0] f(input [7:0] a, input [7:0] n); f = 8'h5; if (n != 0) begin n = k; f = (a / n) | 8'h11; end endfunction assign y = f(a, 8'd3); endmodule
module e3(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] n;
 always_ff @(posedge clk) begin n = 1; if (n != 0) begin n = n - 1; y <= a / n + 8'h3; end end endmodule
module e4(input clk, input [7:0] a, input [1:0] s, output logic [7:0] y); localparam int D = 1;
 always_comb begin int n; y = 0; for (int i = 0; i < 2; i++) begin n = D - i; if (n + 1 != 0) y = y + 1; if (n || i) begin n = 1 - D; y = y ^ (a / 8'(n) + 8'h3); end end end endmodule
module e5(input [7:0] a, output logic [7:0] y); wire [7:0] k = 0; logic [7:0] n;
 always_comb begin n = 3; y = 0; if (n != 0) begin n = k; y = 8'h5 + a / n; end end endmodule
module e6(input [7:0] a, output logic [7:0] y); wire [7:0] k = 0; wire [7:0] n = k == 1 ? 8'd3 : k;
 always_comb y = n == 0 ? 8'h5 : a / n + 8'h5; endmodule
module e7(input [7:0] a, input c, output logic [7:0] y); wire [7:0] k = 0; logic [7:0] n;
 always_comb begin n = a; y = 0; if (n != 0) begin if (c) n = k; else n = 0; y = 8'h5 + a / n; end end endmodule
