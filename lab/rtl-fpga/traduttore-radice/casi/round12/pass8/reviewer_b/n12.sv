module t(input clk, input [7:0] d, input en, output logic [7:0] y);
 logic a [2]; 
 for (genvar g=0;g<2;g++) begin:gg logic [3:0] v; always_ff @(posedge clk) v<=d[g*4+:4]+g; always_ff @(posedge clk) y[g*4+:4] <= $past(v)^{4{en}}; end
endmodule
