module to_table_state(input clk, input go, stop, output logic [2:0] s, output logic busy, done);
  always_ff @(posedge clk) begin done <= 0; case (s) 0: if (go) begin s <= 1; busy <= 1; end 1: s <= stop ? 3'd4 : 3'd2; 2: s <= 3; 3: if (stop) s <= 4; 4: begin s <= 0; busy <= 0; done <= 1; end default: s <= 0; endcase end
endmodule
