//C clk=2,cb=6@1
module q4(input clk, input cb, input en, e2, input [2:0] i, j, input [7:0] a, b, output logic [7:0] v, output o, p);
 always_ff @(posedge clk) if (en && i < 4) v[i] <= a; always_ff @(posedge cb) if (e2 && j >= 4) v[j] <= b; assign o = v[i], p = v[j];
endmodule
