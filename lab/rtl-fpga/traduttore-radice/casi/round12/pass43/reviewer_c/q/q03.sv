module q03(input clk, input [3:0][7:0] a, input [1:0] s, output logic [7:0] y, output logic [31:0] z); // nested tasks modify module vars in comb
 logic [7:0] t0, t1; task sel(input [1:0] k); t0 = a[k]; t1 = a[~k]; endtask always_comb begin sel(s); y = t0 ^ t1; end always_ff @(posedge clk) begin z <= {a[3], a[2]} * {a[1], a[0]}; end endmodule
