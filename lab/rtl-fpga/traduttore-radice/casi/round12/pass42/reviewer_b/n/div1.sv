module e1(input logic [7:0] a, output logic [7:0] y);
 logic [7:0] k;
 always_comb begin k = 8'd3; y = 8'h55; if (k != 0) begin k = k >> 4; y = (a / k) + 8'd1; end end
endmodule
module e2(input logic [7:0] a, output logic [7:0] y);
 logic [7:0] k;
 always_comb begin k = 8'd3; y = 8'h55; if (k == 0) y = 1; else begin k = k - 3; y = 8'd7 + (a % k); end end
endmodule
module e3(input logic [7:0] a, output logic [7:0] y);
 function automatic logic [7:0] f(input logic [7:0] x, input int n); int k; logic [7:0] r; k = n; r = 9;
  if (k != 0) begin k = k / 4; r = 8'(x / k) + 8'd1; end return r; endfunction
 assign y = f(a, 3);
endmodule
module e4 #(int W = 3)(input logic [7:0] a, output logic [7:0] y);
 always_comb begin int n; n = W; y = a; while (n != 0) begin n = n >> 1; y = y ^ (8'(a / n) + 8'd1); end end
endmodule
module e5(input logic [7:0] a, output logic [7:0] y);
 function automatic logic [7:0] f(input logic [7:0] x, input logic [3:0] n); logic [3:0] k; logic [7:0] r; k = n; r = 9;
  if (k != 0) begin k = k - 1; r = k == 0 ? 8'd3 : x; r = r ^ (8'd1 + x / k); end return r; endfunction
 assign y = f(a, 1);
endmodule
