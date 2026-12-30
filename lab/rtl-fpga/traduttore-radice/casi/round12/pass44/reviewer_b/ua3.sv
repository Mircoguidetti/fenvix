module ua3(input clk, input ck [2], input [1:0] d, output logic [1:0] q, output logic [1:0] p);
 always_ff @(posedge clk) if (ck[0]) q <= d;
 always_ff @(posedge clk) p <= {ck[1],ck[0]};
endmodule
