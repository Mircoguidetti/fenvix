module d1(input logic [7:0] a, output logic [7:0] y);
 function automatic logic [7:0] f(input logic [7:0] x, input logic [7:0] n); logic [7:0] k; k = n;
  if (k != 0) begin k = k >> 4; return x / k; end return 8'h55; endfunction
 assign y = f(a, 8'd3);
endmodule
module d2(input logic [7:0] a, output logic [7:0] y);
 logic [7:0] k;
 always_comb begin k = 8'd3; y = 8'h55; if (k != 0) begin k = k >> 4; y = a / k; end end
endmodule
module d3(input logic [7:0] a, output logic [7:0] y);
 logic [7:0] k;
 always_comb begin k = 8'd3; y = 8'h55; if (k == 0) y = 1; else begin k = k - 3; y = (a % k) | 1; end end
endmodule
module d4(input logic clk, input logic [7:0] a, output logic [7:0] y);
 logic [7:0] k; initial k = 0;
 always_ff @(posedge clk) k <= 0;
 always_comb begin y = 8'h55; if (k != 0) y = a / k; end
endmodule
module d5(input logic [7:0] a, output logic [7:0] y);
 always_comb begin y = 0; for (int i = 3; i > 0; i--) if (i != 0) begin i = i - 1;  y = y + a / 8'(i); end end
endmodule
