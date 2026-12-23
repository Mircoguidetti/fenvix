module k_uif_fn_task(input clk, input a, input rst, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, output logic [15:0] q);
function automatic integer f(input integer n); f = 0; unique0 if (n > 4) f = 1; else if (n > 2) f = 2; endfunction localparam N = f(6); reg [N+1:0] r; always @(posedge clk) begin r <= d; q <= r; end
endmodule
