module t_scnt(input clk, input e, output reg [7:0] y, z);
  function automatic [7:0] nx(input [7:0] x); static reg [7:0] n = 0; n = n + 1; return n + x; endfunction
  always @(posedge clk) begin y <= nx(0); if (e) z <= nx(8'd1); end
endmodule
