













module f8(input clk, input [7:0] a, input [2:0] n, output logic [15:0] o);
 logic signed [7:0] m [2]; always_ff @(posedge clk) begin m <= '{default: 4'sd9}; if (n[0]) m <= '{2{a}}; if (n[1]) m <= '{4'sd8, 4'hf}; end assign o = {m[0], m[1]}; endmodule


