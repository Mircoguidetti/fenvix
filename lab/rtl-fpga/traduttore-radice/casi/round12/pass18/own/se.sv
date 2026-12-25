module se(input clk, input [2:0] i, output logic [2:0] s, s1, s2, s3, output logic [4:0] h, h1, h2, h3, h4);
  function [2:0] mut(input [2:0] k); s = k; mut = k; endfunction
  function [2:0] mut1(input [2:0] k); s1 = k; mut1 = k; endfunction
  function [2:0] mut2(input [2:0] k); s2 = k; mut2 = k; endfunction
  function [2:0] mut3(input [2:0] k); s3 = k; mut3 = k; endfunction
  function [4:0] add(input [2:0] a, input [2:0] b); add = a * 5 + b; endfunction
  task put(input [2:0] a, input [2:0] b, output [4:0] c); c = a * 5 + b; endtask
  always @(posedge clk) begin s = i; h = add(s, mut(2)); end
  always @(posedge clk) begin s1 = i; if (s1 == mut1(i + 1)) h1 = 1; else h1 = 2; end
  always @(posedge clk) begin s2 = i; put(s2, mut2(3), h2); end
  always @(posedge clk) begin s3 = i; h3 = 0; while (s3 < mut3(s3 + 1)) h3 = h3 + 1; end
endmodule
