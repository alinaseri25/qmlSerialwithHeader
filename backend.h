#ifndef BACKEND_H
#define BACKEND_H

#include <QObject>
#include <QQuickView>
#include <QByteArray>
#include <QList>
#include <QSerialPort>
#include <QSerialPortInfo>
#include <QDebug>
#include <QTimer>

#include <QJsonDocument>
#include <QJsonParseError>
#include <QJsonObject>
#include <QJsonArray>

#include "../../QtLibraries/packetStructs.hpp"

class Backend : public QObject
{
    Q_OBJECT
public:
    explicit Backend(QObject *parent = nullptr);
    ~Backend();
    void setViewer(QQuickView *_viewer);

private:
    QQuickView *mainViewer;
    QByteArray buffer;
    QList<QByteArray> packets;
    QSerialPort *serialPort = NULL;
    QTimer *packetsProcess;

public slots:
    void onMainLoadCompleted(void);
    void onSetConfiguration(QString portName,
                             int    baudRate,
                             int    dataBits,
                             QString stopBits,
                             QString parity);
    void onRequestAvailablePorts(void);
    void onConnectDisconnectPressed(void);
    void onSendData(QString _msg);

private slots:
    void onSerialReadyRead(void);
    void onPacketsProcessTimeout(void);
    void onErrorOccurred(QSerialPort::SerialPortError error);

signals:
    void setQmlTittle(QString _tittle);
    void dataReceived(QString _msg);
    void availablePortsChanged(QStringList _ports);
    void connectStateChaged(bool _state);
    void tempRead(double _temp);
    void humRead(double _hum);
};

#endif // BACKEND_H
