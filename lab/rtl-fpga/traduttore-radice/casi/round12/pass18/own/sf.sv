module sf(input clk, input [2:0] i, output logic [2:0] s, s1, s2, s3, output logic [4:0] h, h1, h2, h3);
  function [4:0] add(input [2:0] a, input [2:0] b); add = a * 5 + b; endfunction
  always @(posedge clk) begin s = i; h = add(s, s++); end
  always @(posedge clk) begin s1 = i; if (s1 == ++s1) h1 = 1; else h1 = 2; end
  always @(posedge clk) begin s2 = i; h2 = s2 + s2++; end
  always @(posedge clk) begin s3 = i; case (s3) s3++: h3 = 1; s3: h3 = 2; ++s3: h3 = 3; default: h3 = 0; endcase end
endmodule
