module t(input clk, en, input [7:0] a, output logic [7:0] o);
  function automatic [7:0] f(input [2:0] x); case (x) 3'd1: f = 8'h2c; 3'd2: f = 8'hd1; 3'd3: f = 8'h70; 3'd5: f = 8'h2e; default: f = 8'h11; endcase endfunction
  logic [2:0] i; initial begin i = 3; if (f(i) > 8'h20) o = f(~i); else o = f(i) + 1; end
  always_ff @(posedge clk) if (en) o <= a;
endmodule
