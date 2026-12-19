// Revisore esterno del codice, giro 6 (file e1.v del revisore): assegnamento usato come espressione in una funzione usata da un wire
module q(input clk, input a, output y_o, output r_o);
  reg y = 1'b0, z = 1'b0;
  reg [1:0] c = 2'd0;
  function automatic [1:0] f(input [1:0] v);
    reg [1:0] t; t = v; f = t + (t += 2'd1);
  endfunction
  wire [1:0] w = f(c);
  always @(posedge clk) begin c <= c + {1'b0, a}; y <= w[0]; z <= w[1]; end
  assign y_o = y; assign r_o = z;
endmodule
