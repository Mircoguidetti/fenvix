module k6(input clk, input we, re, input [6:0] wa, ra, input [15:0] d, input [1:0] be, output logic [15:0] q, output logic bz);
logic [15:0] m [0:99]; logic [15:0] h; logic f; always_ff @(posedge clk) begin if (we) begin if (be[0]) m[wa][7:0] <= d[7:0]; if (be[1]) m[wa][15:8] <= d[15:8]; end if (re) begin q <= we && wa == ra ? {be[1] ? d[15:8] : m[ra][15:8], be[0] ? d[7:0] : m[ra][7:0]} : m[ra]; end f <= wa == ra; bz <= f & we; end
endmodule
