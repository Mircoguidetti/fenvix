module srl #(parameter D=32)(input clk, ce, d, input [$clog2(D)-1:0] a, output q, output logic [D-1:0] sr=32'hdeadbeef); always_ff @(posedge clk) if(ce) sr<={sr[D-2:0],d}; assign q=sr[a]; endmodule
