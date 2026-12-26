module ci3(input clk, input bit [3:0] x, q, output y, output z, output logic w, output logic v);
assign y = (x ==? q) ? 1'b0 : 1'b1;
assign z = ~(x ==? q);
always_ff @(posedge clk) begin w <= (x inside {q}) == 1'b0; v <= (x ==? q) != 1'b1; end
endmodule
