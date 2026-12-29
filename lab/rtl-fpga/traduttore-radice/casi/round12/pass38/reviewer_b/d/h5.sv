module h5(input clk, input [15:0] x, input signed [15:0] s, input [8:1] v, input [7:-8] n, output logic o, output logic oo);
 always_ff @(posedge clk) begin o <= 1'b0; oo <= (x > 16'd5000 && x < 16'd5009) ? n[$signed(x - 16'd5008)] : 1'd0; end
endmodule
