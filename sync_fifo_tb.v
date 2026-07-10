// Testbench for sync_fifo
`timescale 1ns / 1ps

module sync_fifo_tb;

    localparam DATA_WIDTH = 8;
    localparam FIFO_DEPTH = 4; // small depth to make full/empty easy to exercise

    reg                     clk;
    reg                     rst_n;
    reg                     wr_en, rd_en;
    reg  [DATA_WIDTH-1:0]   data_in;
    wire [DATA_WIDTH-1:0]   data_out;
    wire                    full, empty;

    integer errors = 0;

    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .FIFO_DEPTH(FIFO_DEPTH)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    always #5 clk = ~clk; // 100 MHz

    task write_word(input [DATA_WIDTH-1:0] value);
        begin
            @(negedge clk);
            wr_en   = 1;
            data_in = value;
            @(negedge clk);
            wr_en   = 0;
        end
    endtask

    task read_word(input [DATA_WIDTH-1:0] expected);
        begin
            @(negedge clk);
            rd_en = 1;
            @(negedge clk);
            rd_en = 0;
            if (data_out !== expected) begin
                errors = errors + 1;
                $display("FAIL read: got=%0d expected=%0d", data_out, expected);
            end else begin
                $display("PASS read: got=%0d", data_out);
            end
        end
    endtask

    initial begin
        $dumpfile("sync_fifo_tb.vcd");
        $dumpvars(0, sync_fifo_tb);

        clk     = 0;
        rst_n   = 0;
        wr_en   = 0;
        rd_en   = 0;
        data_in = 0;

        @(negedge clk);
        rst_n = 1;

        // Check empty right after reset
        if (empty !== 1'b1) begin
            errors = errors + 1;
            $display("FAIL: FIFO should be empty after reset");
        end

        // Fill the FIFO completely (depth = 4)
        write_word(8'd10);
        write_word(8'd20);
        write_word(8'd30);
        write_word(8'd40);

        if (full !== 1'b1) begin
            errors = errors + 1;
            $display("FAIL: FIFO should be full after 4 writes");
        end else begin
            $display("PASS: FIFO full flag correct");
        end

        // Attempt to write while full: should be ignored
        write_word(8'd99);

        // Drain the FIFO, checking FIFO order
        read_word(8'd10);
        read_word(8'd20);
        read_word(8'd30);
        read_word(8'd40);

        if (empty !== 1'b1) begin
            errors = errors + 1;
            $display("FAIL: FIFO should be empty after draining");
        end else begin
            $display("PASS: FIFO empty flag correct");
        end

        // Simultaneous write and read
        write_word(8'd77);
        @(negedge clk);
        wr_en   = 1; data_in = 8'd88;
        rd_en   = 1;
        @(negedge clk);
        wr_en = 0; rd_en = 0;
        if (data_out !== 8'd77) begin
            errors = errors + 1;
            $display("FAIL: simultaneous write/read got=%0d expected=77", data_out);
        end else begin
            $display("PASS: simultaneous write/read");
        end

        if (errors == 0)
            $display("\nALL TESTS PASSED");
        else
            $display("\n%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
