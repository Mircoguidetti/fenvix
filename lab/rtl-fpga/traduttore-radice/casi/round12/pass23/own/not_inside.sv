module t(input logic signed [3:0] x, input bit [3:0] q, input bit c, output logic g1,h1,g2,h2,g3,h3,g4,h4,g5,h5,g6,h6,g7,h7);
assign g1 = !(x inside {q}); assign h1 = !(x == q);
assign g2 = ~(x inside {q}); assign h2 = !(x == q);
assign g3 = (x inside {q}) ? 0 : 1; assign h3 = !(x == q);
assign g4 = !(x ==? q); assign h4 = !(x == q);
assign g5 = !(x !=? q); assign h5 = (x == q);
assign g6 = !(x inside {q, 4'd3}); assign h6 = !(x == q || x == 3);
assign g7 = !(x inside {4'd3}); assign h7 = !(x == 3);
endmodule
