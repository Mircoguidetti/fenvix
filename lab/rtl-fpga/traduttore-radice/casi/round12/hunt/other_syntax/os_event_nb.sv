module os_event_nb(input clk, input [7:0] a, output logic [7:0] n); event e; initial n = 0; always @(posedge clk) if (a[0]) ->> e; always @(e) n <= n + 1; endmodule
