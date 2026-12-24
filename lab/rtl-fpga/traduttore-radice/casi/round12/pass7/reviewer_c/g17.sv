module g17(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  function automatic [7:0] pop(input [7:0] x); g = g + 1; pop = x; endfunction
  always_ff @(posedge clk) begin g = a; m = '{pop(b), 8'd0}; if (b[0]) m = '{pop(a), 8'd1}; else m = '{pop(b), 8'd2}; y <= g; z <= m[0] ^ m[1]; end
endmodule
