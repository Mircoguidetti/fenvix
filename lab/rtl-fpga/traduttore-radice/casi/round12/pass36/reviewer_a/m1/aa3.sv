module aa3(input logic clk, input logic [7:0] d, output logic [7:0] q); logic [7:0] p [0:3]; always_ff @(posedge clk) begin p[0]<=d; p[1:3]<=p[0:2]; end assign q=p[3]; endmodule
