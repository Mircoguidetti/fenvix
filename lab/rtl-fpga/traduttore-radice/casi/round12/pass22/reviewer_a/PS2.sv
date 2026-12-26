module t(input clk, input [3:0] a, output logic [7:0] g, h);
  function automatic [7:0] f(input [3:0] x);
    case (x) 4'd0: f = 71; 4'd1: f = 12; 4'd2: f = 200; 4'd3: f = 5; 4'd4: f = 90; 4'd5: f = 33; 4'd6: f = 7; default: f = 111; endcase
  endfunction
  always_ff @(posedge clk) g <= $past(a ^ 4'd5);
  logic [7:0] r; always_ff @(posedge clk) begin r <= a ^ 5; h <= r; end
endmodule
