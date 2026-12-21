// variabile di stato scritta con funzione output, letta da <= (seconda forma, task void con output e input)
module q(input clk, input c, input [3:0] d, output [3:0] o0);
  reg [3:0] r = 4'd0;
  reg [3:0] t;
  function automatic void setv(output logic [3:0] o, input logic [3:0] v); o = v; endfunction
  always @(posedge clk) begin r <= t + d; if (c) setv(t, 4'd9); end
  assign o0 = r;
endmodule
