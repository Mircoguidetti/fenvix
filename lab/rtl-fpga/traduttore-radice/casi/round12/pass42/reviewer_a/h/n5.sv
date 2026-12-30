module g1(input [7:0] a, output logic [7:0] y); logic [7:0] n;
 always_comb begin n = a; y = 0; if (n != 0) begin n = 0; y = a / n + 8'h5; end end endmodule
module g2(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] n; wire [7:0] k = 0;
 always_ff @(posedge clk) begin n = a; y <= 0; if (n != 0) begin n = k; y <= a / n + 8'h3; end end endmodule
module g3(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] n;
 always_ff @(posedge clk) begin n = 3; y <= 0; if (n != 0) begin n = n - 3; y <= (a / n) | 8'h3; end end endmodule
module g4(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] k = 0;
 function automatic [7:0] f(input [7:0] a, input [7:0] n); f = 8'h5; if (n != 0) begin n = 0; f = (a / n) | 8'h11; end endfunction always_ff @(posedge clk) y <= f(a, 8'd3); endmodule
module g5(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] k = 0;
 function automatic [7:0] f(input [7:0] a, input [7:0] n); f = 8'h5; if (n != 0) begin n = k; f = (a / n) | 8'h11; end endfunction always_ff @(posedge clk) y <= f(a, 8'd3); endmodule
module g6(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] k = 0;
 function automatic [7:0] f(input [7:0] a, input [7:0] n); f = 8'h5; if (n != 0) begin n = k; f = (a / n) | 8'h11; end endfunction always_ff @(posedge clk) y <= f(8'h40, 8'd3); endmodule
