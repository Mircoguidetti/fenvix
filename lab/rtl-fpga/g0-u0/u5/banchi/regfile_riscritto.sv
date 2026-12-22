// Prova nostra, NON il chip del cliente: la stessa logica di tb/regfile.sv (iamavolk/UVM_3.1_Testbench, f6afd725) con
// rdata e mem come variabili del modulo invece che dell'interface, la forma che il convertitore chiede (Q5). Serve solo a
// vedere se il resto (memoria, reset asincrono attivo basso) passa da FNX-IR v2.
module regfile_riscritto (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       wr_en,
    input  logic       rd_en,
    input  logic [3:0] addr,
    input  logic [7:0] wdata,
    output logic [7:0] rdata
);
    logic [7:0] mem [16];
    always_ff @(posedge clk, negedge rst_n) begin
        if (rst_n == 0)
            rdata <= '0;
        else begin
            if (wr_en)
                mem[addr] <= wdata;
            else if (rd_en)
                rdata <= mem[addr];
        end
    end
endmodule
