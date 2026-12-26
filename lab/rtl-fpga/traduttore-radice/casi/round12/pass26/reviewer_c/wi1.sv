module wi1(input clk, input bit [2:0] n, r, output logic y0, y1, y2, y3); 
always_comb begin y0 = (n ==? r) -> 0; y1 = (n inside {r}) -> 1'b0; y2 = (n ==? r) <-> 1'b0; y3 = (n ==? r) -> n[0]; end
endmodule
