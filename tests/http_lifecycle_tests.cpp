#include "http_client.hpp"
#include <QCoreApplication>
#include <QElapsedTimer>
#include <QNetworkProxy>
#include <QTcpServer>
#include <QThread>
#include <atomic>
#include <iostream>

namespace {
int failures = 0;
void check(bool condition, const char *description)
{
	if (!condition) {
		++failures;
		std::cerr << "FAIL: " << description << '\n';
	}
}
bool waitFor(const std::function<bool()> &condition, int timeout)
{
	QElapsedTimer timer;
	timer.start();
	while (!condition() && timer.elapsed() < timeout) {
		QCoreApplication::processEvents();
		QThread::msleep(2);
	}
	return condition();
}
} // namespace

int main(int argc, char **argv)
{
	QCoreApplication app(argc, argv);
	for (int cycle = 0; cycle < 3; ++cycle) {
		QTcpServer stalled;
		stalled.setProxy(QNetworkProxy::NoProxy);
		check(stalled.listen(QHostAddress::LocalHost), "start local stalled transport fixture");
		check(Http::HttpClient::init(), "initialize or reinitialize HTTP worker");
		Http::HttpResponse response;
		std::atomic_bool finished{false};
		std::atomic_int queuedExecuted{0};
		check(Http::HttpClient::enqueue([&] {
			      response = Http::HttpClient::get(
				      "https://127.0.0.1:" + std::to_string(stalled.serverPort()), {}, 30000);
			      finished.store(true);
		      }),
		      "start an HTTPS request whose peer never completes TLS");
		check(waitFor([&] { return stalled.hasPendingConnections(); }, 3000), "request reaches stalled peer");
		for (int i = 0; i < 40; ++i)
			Http::HttpClient::enqueue([&] { ++queuedExecuted; });
		QElapsedTimer shutdown;
		shutdown.start();
		Http::HttpClient::cleanup();
		check(shutdown.elapsed() < 2500,
		      "shutdown cancels in-flight transfer without waiting for 30 second timeout");
		check(finished.load() && response.cancelled, "request unwinds as cancelled before worker is joined");
		check(queuedExecuted.load() == 0, "shutdown discards queued jobs instead of draining them");
		check(!Http::HttpClient::enqueue([] {}), "unloading worker refuses new jobs");
		Http::HttpClient::cleanup();
		std::cout << "Shutdown cycle " << cycle + 1 << " cancelled in " << shutdown.elapsed() << " ms\n";
	}
	check(Http::HttpClient::init(), "restart for login ticket safety checks");
	const auto untrusted =
		Http::HttpClient::getLoginTicket("https://passport.biligame.com.attacker.invalid/ticket");
	check(untrusted.status == 0 && untrusted.data.find("不受信任") != std::string::npos,
	      "ticket requests reject untrusted initial hosts before network dispatch");
	Http::HttpClient::cleanup();
	std::cout << "HTTP lifecycle: " << failures << " failure(s)\n";
	return failures ? 1 : 0;
}
