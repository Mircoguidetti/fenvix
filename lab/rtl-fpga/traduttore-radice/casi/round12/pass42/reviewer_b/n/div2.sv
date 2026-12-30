module f1(input logic [7:0] a, output logic [7:0] y);
 logic [7:0] k;
 always_comb begin k = 8'd3; y = 8'h55; if (k != 0) begin k = k >> 4; y = a ^ ((8'd100 / k) + 8'd1); end end
endmodule
module f2(input logic [7:0] a, output logic [7:0] y);
 function automatic logic [7:0] f(input logic [7:0] x, input logic [7:0] n); logic [7:0] k; logic [7:0] r; k = n; r = 9;
  if (k != 0) begin k = k / 4; r = x ^ ((8'd100 / k) + 8'd1); end return r; endfunction
 assign y = f(a, 3);
endmodule
module f3 #(int W = 3)(input logic [7:0] a, output logic [7:0] y);
 always_comb begin int n; n = W; y = a; while (n != 0) begin n = n >> 1; y = y ^ (8'(100 / n) + 8'd1); end end
endmodule
module f4 #(int W = 5)(input logic clk, input logic [7:0] a, output logic [7:0] y);
 logic [7:0] n;
 always_ff @(posedge clk) begin n = W; if (n != 0) begin n = n - 8'd5; y <= a ^ ((8'd100 / n) + 8'd1); end end
endmodule
module f5(input logic [7:0] a, output logic [7:0] y);
 logic [7:0] k;
 always_comb begin k = 8'd0; y = 8'h55; if (k == 0) y = a ^ ((8'd100 / k) + 8'd1); end
endmodule
