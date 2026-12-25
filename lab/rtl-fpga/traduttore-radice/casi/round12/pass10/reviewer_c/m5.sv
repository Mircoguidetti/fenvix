module m5(input clk, input [2:0] i, input [1:0] j, output logic [7:0] y, output logic neg);
 always_ff @(posedge clk) begin : b logic signed [31:0] n, d, q; logic [7:0] t;
  case (i) 0: n = 32'sh80000000; 1: n = 7; 2: n = -100; 3: n = 32'sh7fffffff; 4: n = 1; 5: n = 0; 6: n = 12345; default: n = -1; endcase
  case (j) 0: d = -1; 1: d = 3; 2: d = -7; default: d = 1; endcase
  q = n / d; neg <= q[31]; t = q[7:0] ^ q[15:8] ^ q[31:24]; if (q > 100) t = t + 8'd3; if (q < -5) t = t ^ 8'h55; if (q[3]) t = t - 8'(q % 7); y <= t;
 end
endmodule
