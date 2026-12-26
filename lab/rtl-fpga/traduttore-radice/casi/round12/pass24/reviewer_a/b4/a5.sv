module a5 #(parameter type T = logic [7:0], parameter int N = 3)(input clk, input en, input T d, output T q, output T all [N]);
T p [N]; always_ff @(posedge clk) if (en) begin p[0] <= d; for (int i = 1; i < N; i++) p[i] <= p[i-1]; end assign q = p[N-1]; assign all = p;
endmodule
